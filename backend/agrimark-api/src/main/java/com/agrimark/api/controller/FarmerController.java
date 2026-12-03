package com.agrimark.api.controller;

import com.agrimark.api.dto.FarmerRegistrationRequest;
import com.agrimark.api.dto.FarmerResponse;
import com.agrimark.api.dto.FarmerUpdateRequest;
import com.agrimark.api.service.FarmerService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;

import java.util.List;

@RestController
@RequestMapping("/api/farmers")
@CrossOrigin(origins = "*")
public class FarmerController {

    private final FarmerService farmerService;

    public FarmerController(FarmerService farmerService) {
        this.farmerService = farmerService;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public FarmerResponse registerFarmer(
            @Valid @RequestBody FarmerRegistrationRequest request) {
        return farmerService.registerFarmer(request);
    }


    @PutMapping("/me")
    public FarmerResponse updateMyProfile(
            Authentication authentication,
            @Valid @RequestBody FarmerUpdateRequest request) {
        return farmerService.updateMyProfile(
                authentication.getName(), request);
    }

    @GetMapping
    public List<FarmerResponse> getAllFarmers() {
        return farmerService.getAllFarmers();
    }

    @GetMapping("/{id}")
    public FarmerResponse getFarmerById(@PathVariable Long id) {
        return farmerService.getFarmerById(id);
    }
}
