package com.lapstore.chat.service;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import com.lapstore.chat.domain.ChatMessage;
import com.lapstore.chat.domain.ChatSession;
import com.lapstore.chat.dto.ChatMessageView;
import com.lapstore.chat.event.ChatMessagePosted;
import com.lapstore.chat.event.ChatStateChanged;
import com.lapstore.chat.repo.ChatMessageRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

/** Called inside the caller's transaction so transcript and realtime events commit together. */
@Component
public class ChatTranscript {
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("HH:mm dd/MM")
            .withZone(ZoneId.of("Asia/Ho_Chi_Minh"));
    private final ChatMessageRepository messages;
    private final ApplicationEventPublisher events;

    public ChatTranscript(ChatMessageRepository messages, ApplicationEventPublisher events) {
        this.messages = messages; this.events = events;
    }

    public ChatMessage append(ChatSession session, String sender, String content) {
        ChatMessage m = new ChatMessage();
        m.setSession(session); m.setSenderType(sender); m.setContent(content); m.setSentAt(Instant.now());
        messages.save(m);
        events.publishEvent(new ChatMessagePosted(session.getId(), m.getId(), sender, content, TIME.format(m.getSentAt())));
        return m;
    }

    public void state(ChatSession session) {
        events.publishEvent(new ChatStateChanged(session.getId(), session.getChatType(), session.getStatus()));
    }

    public void handoff(ChatSession session, String note) {
        if ("CLOSED".equals(session.getStatus()) || "HUMAN".equals(session.getChatType())) return;
        session.setChatType("HUMAN"); session.setStatus("OPEN"); session.setHandedOverFromAi(true);
        append(session, "SYSTEM", note);
        state(session);
    }

    public static ChatMessageView view(ChatMessage m) {
        return new ChatMessageView(m.getId(), m.getSenderType(), m.getContent(), TIME.format(m.getSentAt()));
    }
}
