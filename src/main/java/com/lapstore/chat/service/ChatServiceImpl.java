package com.lapstore.chat.service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;
import com.lapstore.chat.ai.ChatAiProperties;
import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.dto.ChatMessageView;
import com.lapstore.chat.dto.ChatSessionRow;
import com.lapstore.chat.dto.ChatSessionView;
import com.lapstore.chat.dto.ChatSnapshot;
import com.lapstore.chat.event.AiReplyRequested;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.sales.repo.CustomerRepository;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** AI work is dispatched after commit. Row locks serialize sends, handoff and late replies. */
@Service
@Transactional
class ChatServiceImpl implements ChatService {
    private static final String CONSULT = "hasAuthority('PORTAL_CONSULT')";
    private final ChatSessionRepository sessions;
    private final ChatMessageRepository messages;
    private final AppUserRepository users;
    private final CustomerRepository customers;
    private final ApplicationEventPublisher events;
    private final ChatAiProperties ai;
    private final ChatTranscript transcript;

    ChatServiceImpl(ChatSessionRepository sessions, ChatMessageRepository messages, AppUserRepository users,
            CustomerRepository customers, ApplicationEventPublisher events, ChatAiProperties ai, ChatTranscript transcript) {
        this.sessions = sessions; this.messages = messages; this.users = users; this.customers = customers;
        this.events = events; this.ai = ai; this.transcript = transcript;
    }

    @Override @Transactional(readOnly = true) @PreAuthorize(CONSULT)
    public List<ChatSessionRow> sessions(String username) {
        var page = PageRequest.of(0, 100);
        return Stream.concat(sessions.findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", page).stream(),
                sessions.findByChatTypeAndAssignedStaff_UsernameOrderByIdDesc("HUMAN", username, page).stream())
                .limit(100).map(s -> new ChatSessionRow(s.getId(), nameOf(s), s.getChatType(), s.getStatus(),
                        messages.findFirstBySession_IdOrderBySentAtDescIdDesc(s.getId())
                                .map(m -> ChatTranscript.view(m).time()).orElse(""))).toList();
    }

    @Override @Transactional(readOnly = true) @PreAuthorize(CONSULT)
    public ChatSessionView session(long sessionId) {
        ChatSession s = find(sessionId); requireVisible(s);
        return new ChatSessionView(s.getId(), nameOf(s));
    }

    @Override @Transactional(readOnly = true) @PreAuthorize(CONSULT)
    public List<ChatMessageView> messages(long sessionId) {
        requireVisible(find(sessionId));
        return messages.findBySession_IdOrderBySentAtAscIdAsc(sessionId).stream().map(ChatTranscript::view).toList();
    }

    @Override @PreAuthorize("hasAuthority('CHAT_REPLY')")
    public void staffReply(long sessionId, String content, String username) {
        String text = checkedText(content, 2000);
        ChatSession s = locked(sessionId);
        requireStaffOwner(s, username);
        if ("CLOSED".equals(s.getStatus())) throw new BusinessException("Phiên chat đã đóng.");
        AppUser me = users.findByUsernameAndDeletedAtIsNull(username)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản nhân viên."));
        if ("AI".equals(s.getChatType())) transcript.handoff(s, "Nhân viên tư vấn đã tiếp nhận cuộc trò chuyện.");
        s.setAssignedStaff(me); s.setChatType("HUMAN"); s.setStatus("OPEN");
        ChatMessage m = transcript.append(s, "STAFF", text); m.setSender(me);
        transcript.state(s);
    }

    @Override @PreAuthorize("hasAuthority('CHAT_REPLY')")
    public void close(long sessionId, String username) {
        ChatSession s = locked(sessionId); requireStaffOwner(s, username);
        if ("CLOSED".equals(s.getStatus())) return;
        s.setStatus("CLOSED"); s.setClosedAt(Instant.now());
        transcript.append(s, "SYSTEM", "Nhân viên đã kết thúc phiên chat. Cảm ơn bạn!");
        transcript.state(s);
    }

    @Override
    public String startChat(String name, String phone) {
        String n = name == null ? "" : name.trim();
        if (n.isEmpty()) throw new BusinessException("Vui lòng nhập tên của bạn.");
        String p = phone == null ? "" : phone.replaceAll("[^0-9+]", "");
        ChatSession s = new ChatSession(); s.setSessionToken(UUID.randomUUID().toString());
        s.setChatType(ai.available() ? "AI" : "HUMAN"); s.setGuestName(n.substring(0, Math.min(120, n.length())));
        if (!p.isEmpty()) {
            s.setGuestPhone(p.substring(0, Math.min(20, p.length())));
            customers.findByPhone(p).ifPresent(s::setCustomer);
        }
        s.setStatus("OPEN"); sessions.save(s);
        transcript.append(s, ai.available() ? "AI" : "SYSTEM", ai.available()
                ? "Xin chào! Mình là trợ lý AI của Lapstore. Bạn muốn mua laptop để làm gì và ngân sách khoảng bao nhiêu? Bạn có thể chọn Gặp nhân viên bất cứ lúc nào."
                : "Xin chào! Bạn đang kết nối với nhân viên tư vấn Lapstore. Hãy để lại nhu cầu và ngân sách để nhân viên hỗ trợ bạn.");
        transcript.state(s);
        return s.getSessionToken();
    }

    @Override @Transactional(readOnly = true)
    public long sessionIdOf(String token) { return byToken(token).getId(); }

    @Override @Transactional(readOnly = true)
    public List<ChatMessageView> history(String token) { return recent(byToken(token).getId()); }

    @Override @Transactional(readOnly = true)
    public ChatSnapshot snapshot(String token) {
        ChatSession s = byToken(token);
        return new ChatSnapshot(s.getChatType(), s.getStatus(), recent(s.getId()));
    }

    @Override
    public ChatMessageView customerSend(String token, String content) {
        String text = checkedText(content, 1000);
        ChatSession s = sessions.lockByToken(cleanToken(token)).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat."));
        if ("CLOSED".equals(s.getStatus())) throw new BusinessException("Phiên chat đã kết thúc. Hãy bắt đầu phiên mới.");
        if ("WAITING".equals(s.getStatus())) throw new BusinessException("Trợ lý đang trả lời tin trước. Bạn vui lòng đợi một chút.");
        if (messages.countBySession_IdAndSenderType(s.getId(), "GUEST") >= Math.clamp(ai.maxSessionMessages(), 5, 200))
            throw new BusinessException("Phiên chat đã đạt giới hạn tin nhắn. Vui lòng bắt đầu phiên mới.");
        messages.findFirstBySession_IdAndSenderTypeOrderByIdDesc(s.getId(), "GUEST").ifPresent(last -> {
            if (last.getSentAt().plusSeconds(Math.clamp(ai.minMessageIntervalSeconds(), 1, 10)).isAfter(Instant.now()))
                throw new BusinessException("Bạn gửi tin hơi nhanh. Vui lòng chờ vài giây rồi thử lại.");
        });
        ChatMessage m = transcript.append(s, "GUEST", text);
        if ("AI".equals(s.getChatType())) {
            if (ai.available()) {
                s.setStatus("WAITING"); transcript.state(s);
                events.publishEvent(new AiReplyRequested(s.getId(), m.getId()));
            } else transcript.handoff(s, "Phiên chat đã được chuyển tới nhân viên tư vấn.");
        }
        return ChatTranscript.view(m);
    }

    @Override
    public void handoff(String token) {
        ChatSession s = sessions.lockByToken(cleanToken(token)).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat."));
        if ("CLOSED".equals(s.getStatus())) throw new BusinessException("Phiên chat đã kết thúc.");
        transcript.handoff(s, "Bạn đã được chuyển tới nhân viên tư vấn. Lịch sử trò chuyện được giữ nguyên.");
    }

    @Override
    public void end(String token) {
        ChatSession s = sessions.lockByToken(cleanToken(token)).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat."));
        if ("CLOSED".equals(s.getStatus())) return;
        s.setStatus("CLOSED"); s.setClosedAt(Instant.now());
        transcript.append(s, "SYSTEM", "Cuộc trò chuyện đã kết thúc."); transcript.state(s);
    }

    @Override @Transactional(readOnly = true)
    public void validateStaffSubscription(long sessionId, String username) { requireStaffOwner(find(sessionId), username); }

    private List<ChatMessageView> recent(long id) {
        var rows = new ArrayList<>(messages.findBySession_IdOrderByIdDesc(id, PageRequest.of(0, 100)));
        Collections.reverse(rows); return rows.stream().map(ChatTranscript::view).toList();
    }
    private ChatSession locked(long id) { return sessions.lockById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat.")); }
    private ChatSession find(long id) { return sessions.findWithCustomerById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat.")); }
    private ChatSession byToken(String token) { return sessions.findBySessionToken(cleanToken(token)).orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat.")); }
    private static String cleanToken(String token) { return token == null ? "" : token.trim(); }
    private static String checkedText(String value, int max) {
        String text = value == null ? "" : value.trim();
        if (text.isEmpty()) throw new BusinessException("Tin nhắn không được để trống.");
        if (text.length() > max) throw new BusinessException("Tin nhắn tối đa " + max + " ký tự.");
        return text;
    }
    private static void requireStaffOwner(ChatSession s, String username) {
        if (s.getAssignedStaff() != null && !s.getAssignedStaff().getUsername().equals(username))
            throw new BusinessException("Phiên chat này đang do nhân viên khác phụ trách.");
    }
    private static void requireVisible(ChatSession s) {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) throw new BusinessException("Bạn cần đăng nhập.");
        requireStaffOwner(s, auth.getName());
    }
    private static String nameOf(ChatSession s) {
        return s.getGuestName() != null && !s.getGuestName().isBlank() ? s.getGuestName() : "Khách";
    }
}
