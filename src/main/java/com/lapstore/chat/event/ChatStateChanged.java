package com.lapstore.chat.event;

public record ChatStateChanged(long sessionId, String mode, String status) {}
