package com.agrimark.api.dto;

import java.time.LocalDateTime;

public record FarmerResponse(
    Long id,
    String fullName,
    String phoneNumber,
    String email,
    String location,
    LocalDateTime createdAt
) {}
