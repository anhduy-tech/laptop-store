package com.lapstore.chat.event;

/** Một tin vừa được lưu (hoặc thông báo hệ thống). sender: GUEST | STAFF | AI | SYSTEM. */
public record ChatMessagePosted(long sessionId, Long id, String sender, String content, String time) {
    public ChatMessagePosted(long sessionId, String sender, String content, String time) {
        this(sessionId, null, sender, content, time);
    }
}
