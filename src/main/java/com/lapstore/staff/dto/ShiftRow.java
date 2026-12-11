package com.lapstore.staff.dto;

public record ShiftRow(
        Long id,
        Long userId,
        Long templateId,
        Long branchId,
        String workDateIso,
        String date,
        String userName,
        String shift,
        String branch,
        String statusLabel,
        String statusCode,
        boolean editable) {}
