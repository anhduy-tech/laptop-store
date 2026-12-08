package com.lapstore.chat.dto;

import java.util.List;

public record ChatSnapshot(String mode, String status, List<ChatMessageView> messages) {}
