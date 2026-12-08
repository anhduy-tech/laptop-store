package com.lapstore.chat.dto;

/** sender: GUEST | STAFF | AI; time đã định dạng. */
public record ChatMessageView(Long id, String sender, String content, String time) {
    public ChatMessageView(String sender, String content, String time) { this(null, sender, content, time); }
}
