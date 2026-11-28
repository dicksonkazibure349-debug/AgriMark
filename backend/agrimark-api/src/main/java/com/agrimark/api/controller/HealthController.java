package com.agrimark.api.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class HealthController {

    @GetMapping("/api/health")
    public Map<String, String> health() {
        return Map.of(
            "application", "AgriMark",
            "status", "UP",
            "message", "AgriMark Backend is running successfully"
        );
    }
}
