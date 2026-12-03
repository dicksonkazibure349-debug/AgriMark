package com.agrimark.api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record FarmerUpdateRequest(
        @NotBlank @Size(min = 2, max = 100) String fullName,
        @NotBlank @Size(min = 7, max = 20) String phoneNumber,
        @NotBlank @Size(min = 2, max = 150) String location
) {}
