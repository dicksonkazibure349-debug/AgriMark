package com.agrimark.api.service;

import com.agrimark.api.dto.FarmerRegistrationRequest;
import com.agrimark.api.dto.FarmerResponse;
import com.agrimark.api.dto.FarmerUpdateRequest;
import com.agrimark.api.entity.Farmer;
import com.agrimark.api.repository.FarmerRepository;
import com.agrimark.api.exception.ResourceNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Locale;

@Service
public class FarmerService {

    private final FarmerRepository farmerRepository;
    private final PasswordEncoder passwordEncoder;

    public FarmerService(
            FarmerRepository farmerRepository,
            PasswordEncoder passwordEncoder) {
        this.farmerRepository = farmerRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public FarmerResponse registerFarmer(FarmerRegistrationRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        String phone = request.phoneNumber().trim();

        if (farmerRepository.existsByEmail(email)) {
            throw new IllegalArgumentException("Email already registered");
        }

        if (farmerRepository.existsByPhoneNumber(phone)) {
            throw new IllegalArgumentException("Phone number already registered");
        }

        Farmer farmer = new Farmer();
        farmer.setFullName(request.fullName().trim());
        farmer.setEmail(email);
        farmer.setPhoneNumber(phone);
        farmer.setLocation(request.location().trim());
        farmer.setPasswordHash(passwordEncoder.encode(request.password()));

        return toResponse(farmerRepository.save(farmer));
    }


    public FarmerResponse updateMyProfile(
            String authenticatedEmail,
            FarmerUpdateRequest request) {

        Farmer farmer = farmerRepository.findByEmail(authenticatedEmail)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Farmer not found"));

        String phone = request.phoneNumber().trim();

        farmerRepository.findByPhoneNumber(phone).ifPresent(existing -> {
            if (!existing.getId().equals(farmer.getId())) {
                throw new IllegalArgumentException("Phone number already registered");
            }
        });

        farmer.setFullName(request.fullName().trim());
        farmer.setPhoneNumber(phone);
        farmer.setLocation(request.location().trim());

        return toResponse(farmerRepository.save(farmer));
    }

    public List<FarmerResponse> getAllFarmers() {
        return farmerRepository.findAll()
                .stream()
                .map(this::toResponse)
                .toList();
    }

    public FarmerResponse getFarmerById(Long id) {
        Farmer farmer = farmerRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Farmer not found with ID: " + id));

        return toResponse(farmer);
    }

    private FarmerResponse toResponse(Farmer farmer) {
        return new FarmerResponse(
                farmer.getId(),
                farmer.getFullName(),
                farmer.getPhoneNumber(),
                farmer.getEmail(),
                farmer.getLocation(),
                farmer.getCreatedAt()
        );
    }
}
