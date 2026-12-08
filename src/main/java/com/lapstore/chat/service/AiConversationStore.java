package com.lapstore.chat.service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import com.lapstore.chat.ai.ChatAiProperties;
import com.lapstore.chat.domain.AiToolCallLog;
import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.repo.AiToolCallLogRepository;
import com.lapstore.chat.repo.ChatMessageRepository;
import com.lapstore.chat.repo.ChatSessionRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/** Short independent transactions only; no HTTP request runs under a DB transaction. */
@Service
@Transactional(propagation = Propagation.REQUIRES_NEW)
public class AiConversationStore {
    private final ChatSessionRepository sessions;
    private final ChatMessageRepository messages;
    private final AiToolCallLogRepository logs;
    private final ChatTranscript transcript;
    private final ChatAiProperties config;

    public AiConversationStore(ChatSessionRepository sessions, ChatMessageRepository messages,
            AiToolCallLogRepository logs, ChatTranscript transcript, ChatAiProperties config) {
        this.sessions = sessions; this.messages = messages; this.logs = logs; this.transcript = transcript; this.config = config;
    }

    public List<Map<String, Object>> context(long sessionId, long messageId) {
        if (!pending(sessions.lockById(sessionId).orElse(null), messageId)) return List.of();
        List<ChatMessage> recent = new ArrayList<>(messages.findBySession_IdOrderByIdDesc(sessionId,
                PageRequest.of(0, Math.clamp(config.historyMessages(), 2, 30))));
        Collections.reverse(recent);
        List<Map<String, Object>> out = new ArrayList<>();
        for (ChatMessage m : recent) {
            if (!List.of("GUEST", "AI").contains(m.getSenderType())) continue;
            String safe = redact(m.getContent());
            out.add(Map.of("role", "GUEST".equals(m.getSenderType()) ? "user" : "assistant",
                    "content", safe.substring(0, Math.min(safe.length(), 4000))));
        }
        return out;
    }

    public boolean isPending(long sessionId, long messageId) {
        return pending(sessions.lockById(sessionId).orElse(null), messageId);
    }

    public boolean complete(long sessionId, long messageId, String answer) {
        ChatSession session = sessions.lockById(sessionId).orElse(null);
        if (!pending(session, messageId)) return false;
        transcript.append(session, "AI", answer);
        session.setStatus("OPEN"); transcript.state(session);
        return true;
    }

    public String selectionContext(long sessionId) {
        return logs.findFirstByChatSession_IdAndToolNameOrderByIdDesc(sessionId, "recommendation_context")
                .map(AiToolCallLog::getArguments).orElse("[]");
    }

    public String requirementsContext(long sessionId) {
        return logs.findFirstByChatSession_IdAndToolNameOrderByIdDesc(sessionId, "resolveCustomerRequest")
                .map(AiToolCallLog::getArguments).orElse("{}");
    }

    public boolean completeWithSelection(long sessionId, long messageId, String answer, String selection) {
        ChatSession session = sessions.lockById(sessionId).orElse(null);
        if (!pending(session, messageId)) return false;
        transcript.append(session, "AI", answer);
        toolLog(sessionId, messageId, "recommendation_context", selection, true, 0, "Public catalog selection in displayed order");
        session.setStatus("OPEN"); transcript.state(session);
        return true;
    }

    public void fallback(long sessionId, long messageId) {
        ChatSession session = sessions.lockById(sessionId).orElse(null);
        if (pending(session, messageId)) transcript.handoff(session,
                "Trợ lý AI chưa trả lời được lúc này. Phiên chat đã được chuyển tới nhân viên tư vấn; lịch sử của bạn được giữ nguyên.");
    }

    public void handoff(long sessionId, long messageId) {
        ChatSession session = sessions.lockById(sessionId).orElse(null);
        if (pending(session, messageId)) transcript.handoff(session,
                "Bạn đã được chuyển tới nhân viên tư vấn. Nhân viên có thể xem lịch sử để tiếp tục hỗ trợ bạn.");
    }

    public void toolLog(long sessionId, long messageId, String name, String arguments, boolean ok, int latency,
                        String summary) {
        AiToolCallLog row = new AiToolCallLog();
        row.setChatSession(sessions.getReferenceById(sessionId));
        row.setMessage(messages.getReferenceById(messageId));
        row.setToolName(name.substring(0, Math.min(60, name.length())));
        row.setArguments(arguments); row.setStatus(ok ? "OK" : "ERROR"); row.setLatencyMs(latency);
        row.setResultSummary(summary.substring(0, Math.min(500, summary.length())));
        logs.save(row);
    }

    public void recoverExpired() {
        // Covers restarts and abandoned jobs. All turns have a hard 90s default deadline.
        Instant before = Instant.now().minusSeconds(Math.clamp(config.turnTimeoutSeconds(), 10, 180) + 120);
        for (Long id : sessions.findExpiredAiIds(before, PageRequest.of(0, 50))) {
            ChatSession s = sessions.lockById(id).orElseThrow();
            if ("AI".equals(s.getChatType()) && "WAITING".equals(s.getStatus()) && s.getUpdatedAt().isBefore(before))
                transcript.handoff(s, "Phiên tư vấn đã được chuyển tới nhân viên sau khi kết nối AI bị gián đoạn.");
        }
    }

    private boolean pending(ChatSession session, long messageId) {
        return session != null && "AI".equals(session.getChatType()) && "WAITING".equals(session.getStatus())
                && messages.findFirstBySession_IdAndSenderTypeOrderByIdDesc(session.getId(), "GUEST")
                    .map(m -> m.getId() == messageId).orElse(false);
    }

    static String redact(String text) {
        return text.replaceAll("(?i)[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}", "[email]")
                .replaceAll("(?<!\\d)(?:\\+84|0[35789])(?:[ .-]?\\d){8,9}(?!\\d)", "[số điện thoại]");
    }
}
