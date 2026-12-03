package com.lapstore.aftersales.dto;

public record ReturnStatusView(String code, String type, String status, String label, String reason,
        String requestedAt, String resolvedAt, String resolutionNote) {}
