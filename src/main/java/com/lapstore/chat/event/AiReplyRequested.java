package com.lapstore.chat.event;

public record AiReplyRequested(long sessionId, long messageId) {}
