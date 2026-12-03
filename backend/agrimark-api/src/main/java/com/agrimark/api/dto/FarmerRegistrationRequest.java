package com.agrimark.api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record FarmerRegistrationRequest(
    @NotBlank
    @Size(min = 2, max = 100)
    String fullName,

    @NotBlank
    String phoneNumber,

    @NotBlank
    @Email
    String email,

    @NotBlank
    String location,

    @NotBlank
    @Size(min = 8, max = 100)
    String password
) {}
