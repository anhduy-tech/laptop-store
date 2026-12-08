package com.lapstore.internalai;

import com.lapstore.chat.ai.ChatAiProperties;
import com.lapstore.internalai.InternalAiPlanner.Request;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

/** Ephemeral conversations only. This class has no access to chat repositories or writable business services. */
@Service
public class InternalAiService {
    private static final Logger log = LoggerFactory.getLogger(InternalAiService.class);
    private static final long TTL = Duration.ofMinutes(30).toMillis();
    private final InternalAiPlanner planner;
    private final InternalAiQueries queries;
    private final InternalAiProperties config;
    private final ChatAiProperties modelConfig;
    private final InternalAiDatabase database;
    private final Map<String, Conversation> conversations = new ConcurrentHashMap<>();
    private final ThreadPoolExecutor executor = new ThreadPoolExecutor(2,2,0,TimeUnit.SECONDS,
            new ArrayBlockingQueue<>(16),Thread.ofPlatform().daemon().name("internal-ai-",0).factory(),new ThreadPoolExecutor.AbortPolicy());
    public record Message(long id, String sender, String content, InternalAiQueries.Result result) {}
    public record Snapshot(String id, String status, List<Message> messages, String notice) {}
    private static final class Conversation {
        final String id = UUID.randomUUID().toString();
        final String httpSession;
        final InternalAiAccess owner;
        final List<Message> messages = new ArrayList<>();
        final Map<String,String> requests = new java.util.HashMap<>();
        List<Map<String,Object>> selection = List.of();
        Request previous;
        volatile long touched=System.currentTimeMillis();
        long lastSent;
        boolean pending, closed;
        Conversation(String httpSession, InternalAiAccess owner) {this.httpSession=httpSession;this.owner=owner;}
    }
    public InternalAiService(InternalAiPlanner planner, InternalAiQueries queries, InternalAiProperties config,
            ChatAiProperties modelConfig, InternalAiDatabase database) {
        this.planner=planner;this.queries=queries;this.config=config;this.modelConfig=modelConfig;this.database=database;
    }
    public synchronized Snapshot start(String httpSession, InternalAiAccess access) {
        sweep();
        if (conversations.size()>=512) throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,"Hệ thống đang có nhiều hội thoại, vui lòng thử lại sau.");
        // One conversation per login and portal; do not let repeated starts exhaust the memory budget.
        conversations.values().stream().filter(c->c.httpSession.equals(httpSession)&&c.owner.username().equals(access.username())&&c.owner.portal()==access.portal())
                .toList().forEach(c->{synchronized(c){c.closed=true;conversations.remove(c.id,c);}});
        var c=new Conversation(httpSession,access);conversations.put(c.id,c);return snapshot(c);
    }
    public Snapshot state(String httpSession, InternalAiAccess access, String id) {
        var c=owned(httpSession,access,id);synchronized(c){c.touched=System.currentTimeMillis();return snapshot(c);}
    }
    public Snapshot send(String httpSession, InternalAiAccess access, String id, String requestId, String content) {
        if (requestId==null || !requestId.matches("[A-Za-z0-9-]{8,64}") || content==null || content.isBlank() || content.length()>2000)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Câu hỏi cần có nội dung, tối đa 2.000 ký tự.");
        var c=owned(httpSession,access,id);
        synchronized(c) {
            String existing=c.requests.get(requestId);
            if(existing!=null) {
                if(!existing.equals(content))throw new ResponseStatusException(HttpStatus.CONFLICT,"Mã yêu cầu đã dùng cho câu hỏi khác.");
                return snapshot(c);
            }
            if(!config.enabled()||modelConfig.apiKey()==null||modelConfig.apiKey().isBlank())throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,"AI chưa được cấu hình.");
            if(!database.configured(access.portal()))throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,"Chưa cấu hình kết nối DB chỉ đọc cho trợ lý nội bộ.");
            if(c.pending)throw new ResponseStatusException(HttpStatus.CONFLICT,"Đang xử lý câu hỏi trước.");
            if(c.messages.size()>=100)throw new ResponseStatusException(HttpStatus.CONFLICT,"Hội thoại đã đủ 100 tin nhắn. Hãy tạo cuộc trò chuyện mới.");
            long now=System.currentTimeMillis();
            if(now-c.lastSent<2000)throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,"Vui lòng chờ 2 giây trước khi gửi tiếp.");
            c.messages.add(new Message(c.messages.size()+1,"USER",content.strip(),null));
            c.pending=true;c.lastSent=now;c.touched=now;c.requests.put(requestId,content);
            try { executor.execute(()->process(c,access)); }
            catch (java.util.concurrent.RejectedExecutionException e) {
                c.pending=false;c.messages.removeLast();c.requests.remove(requestId);
                throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,"AI đang bận. Vui lòng thử lại sau.");
            }
            return snapshot(c);
        }
    }
    public void end(String httpSession, InternalAiAccess access, String id) {
        var c=owned(httpSession,access,id);synchronized(c){c.closed=true;conversations.remove(id,c);}
    }
    private void process(Conversation c, InternalAiAccess access) {
        long deadline=System.nanoTime()+Duration.ofSeconds(90).toNanos();
        String message; InternalAiQueries.Outcome outcome=null; Request request=null;
        try {
            List<String> questions; List<Map<String,Object>> selection; Request previous;
            synchronized(c){if(c.closed)return;questions=c.messages.stream().filter(m->m.sender().equals("USER")).map(Message::content).toList();selection=c.selection;previous=c.previous;}
            request=planner.resolve(access,questions,previous,selection,deadline);
            access.require(request.action());
            synchronized(c){if(c.closed)return;}
            if(System.nanoTime()>deadline)throw new IllegalStateException("Turn timeout");
            if(java.util.Set.of("advice","clarify","refuse").contains(request.action()))message=request.message();
            else {outcome=queries.execute(access,request,selection);message="";}
        } catch(InternalAiQueries.Clarification e){message=e.getMessage();request=null;}
        catch(AccessDeniedException e){message="Bạn không có quyền tra cứu dữ liệu này tại cổng đang sử dụng.";request=null;}
        catch(Exception e){
            // Exception messages can include SQL/parameters. Log only a category, never the prompt or customer data.
            log.warn("Internal AI request failed: {}",e.getClass().getSimpleName());
            message="Chưa tra cứu được dữ liệu do lỗi kết nối hoặc phân tích câu hỏi. Bạn có thể thử lại; tôi chưa có số liệu để kết luận.";request=null;
        }
        synchronized(c){
            if(c.closed||System.currentTimeMillis()-c.touched>TTL)return;
            if(System.nanoTime()>deadline){message="Lượt tra cứu đã quá thời gian. Vui lòng gửi lại câu hỏi.";outcome=null;request=null;}
            c.messages.add(new Message(c.messages.size()+1,"AI",message,outcome==null?null:outcome.result()));
            if(outcome!=null){c.selection=outcome.selection();c.previous=request;}
            c.pending=false;
        }
    }
    private Conversation owned(String session, InternalAiAccess access,String id) {
        var c=conversations.get(id);
        if(c==null)throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Hội thoại đã hết hạn. Hãy tạo cuộc trò chuyện mới.");
        synchronized(c){
            if(!c.httpSession.equals(session)||!c.owner.equals(access))throw new AccessDeniedException("Không có quyền đọc hội thoại này.");
            if(c.closed||System.currentTimeMillis()-c.touched>TTL){c.closed=true;conversations.remove(id,c);throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Hội thoại đã hết hạn.");}
        }
        return c;
    }
    private Snapshot snapshot(Conversation c) {
        return new Snapshot(c.id,c.pending?"WAITING":"OPEN",List.copyOf(c.messages),
                "Chỉ tra cứu. Lịch sử lưu tạm trong phiên đăng nhập, mất sau 30 phút không hoạt động hoặc khi máy chủ khởi động lại.");
    }
    public void discardSession(String id){conversations.values().stream().filter(c->c.httpSession.equals(id)).toList().forEach(c->{synchronized(c){c.closed=true;conversations.remove(c.id,c);}});}
    @Scheduled(fixedDelay=60000) public void sweep(){long now=System.currentTimeMillis();conversations.values().stream().filter(c->now-c.touched>TTL).toList().forEach(c->{synchronized(c){if(now-c.touched>TTL){c.closed=true;conversations.remove(c.id,c);}}});}
    @jakarta.annotation.PreDestroy public void close(){executor.shutdownNow();conversations.clear();}
}
