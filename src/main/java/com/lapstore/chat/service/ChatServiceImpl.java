package com.lapstore.chat.service;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.event.ChatMessagePosted;
import com.lapstore.sales.repo.CustomerRepository;
import com.lapstore.chat.dto.ChatMessageView;
import com.lapstore.chat.dto.ChatSessionRow;
import com.lapstore.chat.dto.ChatSessionView;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;

/**
 * Tư vấn trực tuyến (CO-01, CO-02), phần nhân viên. Phiên HUMAN: ai trả lời trước thì nhận phiên.
 * Chưa có WebSocket và trợ lý AI (bước 10 – điểm cộng); trang chat tải lại để thấy tin mới.
 */
@Service
@Transactional
class ChatServiceImpl implements ChatService {
    private static final String CONSULT = "hasAuthority('PORTAL_CONSULT')";
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("HH:mm dd/MM")
            .withZone(ZoneId.of("Asia/Ho_Chi_Minh"));
    private static final int MAX_SESSIONS = 100;

    private final ChatSessionRepository sessions;
    private final ChatMessageRepository messages;
    private final AppUserRepository users;
    private final CustomerRepository customers;
    private final ApplicationEventPublisher events;

    ChatServiceImpl(ChatSessionRepository sessions, ChatMessageRepository messages, AppUserRepository users,
            CustomerRepository customers, ApplicationEventPublisher events) {
        this.sessions = sessions;
        this.messages = messages;
        this.users = users;
        this.customers = customers;
        this.events = events;
    }

    @Override
    @Transactional(readOnly = true)
    @PreAuthorize(CONSULT)
    public List<ChatSessionRow> sessions(String username) {
        var page = PageRequest.of(0, MAX_SESSIONS);
        return Stream.concat(
                sessions.findByChatTypeAndAssignedStaffIsNullOrderByIdDesc("HUMAN", page).stream(),
                sessions.findByChatTypeAndAssignedStaff_UsernameOrderByIdDesc("HUMAN", username, page).stream())
                .limit(MAX_SESSIONS).map(s -> {
                    String last = messages.findFirstBySession_IdOrderBySentAtDescIdDesc(s.getId())
                            .map(m -> FMT.format(m.getSentAt())).orElse("");
                    return new ChatSessionRow(s.getId(), nameOf(s), s.getChatType(), s.getStatus(), last);
                }).toList();
    }

    @Override
    @Transactional(readOnly = true)
    @PreAuthorize(CONSULT)
    public ChatSessionView session(long sessionId) {
        ChatSession s = find(sessionId);
        return new ChatSessionView(s.getId(), nameOf(s));
    }

    @Override
    @Transactional(readOnly = true)
    @PreAuthorize(CONSULT)
    public List<ChatMessageView> messages(long sessionId) {
        find(sessionId);
        return messages.findBySession_IdOrderBySentAtAscIdAsc(sessionId).stream()
                .map(m -> new ChatMessageView(m.getSenderType(), m.getContent(), FMT.format(m.getSentAt())))
                .toList();
    }

    @Override
    @PreAuthorize("hasAuthority('CHAT_REPLY')")
    public void staffReply(long sessionId, String content, String username) {
        ChatSession s = find(sessionId);
        if ("CLOSED".equals(s.getStatus()))
            throw new BusinessException("Phiên chat đã đóng.");
        AppUser me = users.findByUsernameAndDeletedAtIsNull(username)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản nhân viên: " + username));
        if (s.getAssignedStaff() != null && !s.getAssignedStaff().getId().equals(me.getId()))
            throw new BusinessException("Phiên chat này đang do nhân viên khác phụ trách.");
        if (s.getAssignedStaff() == null) s.setAssignedStaff(me);
        s.setStatus("OPEN");

        ChatMessage m = new ChatMessage();
        m.setSession(s);
        m.setSenderType("STAFF");
        m.setSender(me);
        m.setContent(content);
        m.setSentAt(Instant.now());
        messages.save(m);
        events.publishEvent(new ChatMessagePosted(sessionId, "STAFF", content, FMT.format(m.getSentAt())));
    }

    @Override
    @PreAuthorize("hasAuthority('CHAT_REPLY')")
    public void close(long sessionId, String username) {
        ChatSession s = find(sessionId);
        if ("CLOSED".equals(s.getStatus())) return;
        s.setStatus("CLOSED");
        s.setClosedAt(Instant.now());
        events.publishEvent(new ChatMessagePosted(sessionId, "SYSTEM", "Nhân viên đã kết thúc phiên chat. Cảm ơn bạn!", ""));
    }

    // ------------------------------------------------------------------ phía khách

    private static final int MAX_LEN = 1000;

    @Override
    public String startChat(String name, String phone) {
        String n = name == null ? "" : name.trim();
        if (n.isEmpty()) throw new BusinessException("Vui lòng nhập tên của bạn.");
        String p = phone == null ? "" : phone.replaceAll("[^0-9+]", "");
        ChatSession s = new ChatSession();
        s.setSessionToken(UUID.randomUUID().toString());
        s.setChatType("HUMAN");
        s.setGuestName(n.length() > 120 ? n.substring(0, 120) : n);
        if (!p.isEmpty()) {
            s.setGuestPhone(p.length() > 20 ? p.substring(0, 20) : p);
            customers.findByPhone(p).ifPresent(s::setCustomer);
        }
        s.setStatus("OPEN");
        sessions.save(s);
        return s.getSessionToken();
    }

    @Override
    @Transactional(readOnly = true)
    public long sessionIdOf(String token) {
        return byToken(token).getId();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ChatMessageView> history(String token) {
        return messages.findBySession_IdOrderBySentAtAscIdAsc(byToken(token).getId()).stream()
                .map(m -> new ChatMessageView(m.getSenderType(), m.getContent(), FMT.format(m.getSentAt()))).toList();
    }

    @Override
    public ChatMessageView customerSend(String token, String content) {
        String text = content == null ? "" : content.trim();
        if (text.isEmpty()) throw new BusinessException("Tin nhắn không được để trống.");
        if (text.length() > MAX_LEN) throw new BusinessException("Tin nhắn tối đa " + MAX_LEN + " ký tự.");
        ChatSession s = byToken(token);
        if ("CLOSED".equals(s.getStatus())) throw new BusinessException("Phiên chat đã kết thúc. Hãy bắt đầu phiên mới.");

        ChatMessage m = new ChatMessage();
        m.setSession(s);
        m.setSenderType("GUEST");
        m.setContent(text);
        m.setSentAt(Instant.now());
        messages.save(m);
        ChatMessageView view = new ChatMessageView("GUEST", text, FMT.format(m.getSentAt()));
        events.publishEvent(new ChatMessagePosted(s.getId(), view.sender(), view.content(), view.time()));
        return view;
    }

    private ChatSession byToken(String token) {
        return sessions.findBySessionToken(token == null ? "" : token.trim())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat."));
    }

    private ChatSession find(long id) {
        return sessions.findWithCustomerById(id)
                .orElseThrow(() -> new NotFoundException("Không tìm thấy phiên chat."));
    }

    private static String nameOf(ChatSession s) {
        if (s.getCustomer() != null && s.getCustomer().getFullName() != null) return s.getCustomer().getFullName();
        return s.getGuestName() != null && !s.getGuestName().isBlank() ? s.getGuestName() : "Khách";
    }
}
