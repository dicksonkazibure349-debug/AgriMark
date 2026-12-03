package com.agrimark.api.service;

import com.agrimark.api.dto.AuthResponse;
import com.agrimark.api.exception.InvalidCredentialsException;
import com.agrimark.api.dto.LoginRequest;
import com.agrimark.api.dto.FarmerRegistrationRequest;
import com.agrimark.api.dto.FarmerResponse;
import com.agrimark.api.entity.Farmer;
import com.agrimark.api.repository.FarmerRepository;
import com.agrimark.api.security.JwtService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.Locale;

@Service
public class AuthService {

    private final FarmerRepository farmerRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final FarmerService farmerService;

    @Value("${app.jwt.expiration:3600000}")
    private long expiration;

    public AuthService(
            FarmerRepository farmerRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            FarmerService farmerService) {
        this.farmerRepository = farmerRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.farmerService = farmerService;
    }


    public AuthResponse register(FarmerRegistrationRequest request) {
        FarmerResponse user = farmerService.registerFarmer(request);
        String token = jwtService.generateToken(user.email());

        return new AuthResponse("Bearer", token, expiration / 1000, user);
    }

    public AuthResponse login(LoginRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);

        Farmer farmer = farmerRepository.findByEmail(email)
                .orElseThrow(() -> new InvalidCredentialsException());

        if (!passwordEncoder.matches(request.password(), farmer.getPasswordHash())) {
            throw new InvalidCredentialsException();
        }

        String token = jwtService.generateToken(email);

        FarmerResponse user = new FarmerResponse(
                farmer.getId(),
                farmer.getFullName(),
                farmer.getPhoneNumber(),
                farmer.getEmail(),
                farmer.getLocation(),
                farmer.getCreatedAt()
        );

        return new AuthResponse("Bearer", token, expiration / 1000, user);
    }
}
