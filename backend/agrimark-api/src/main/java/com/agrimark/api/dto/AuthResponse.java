package com.agrimark.api.dto;

public record AuthResponse(
    String tokenType,
    String accessToken,
    long expiresIn,
    FarmerResponse user
) {}
