package com.informaju.common.api;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

/**
 * Endpoint de verificação de integridade operacional do backend.
 */
@RestController
@RequestMapping("/api/v1/health")
public class HealthController {

    @Value("${app.version:0.1.0-mvp}")
    private String appVersion;

    @GetMapping
    public ResponseEntity<ApiResponse<Map<String, Object>>> checkHealth() {
        Map<String, Object> status = Map.of(
            "status", "UP",
            "service", "informaju-backend",
            "version", appVersion,
            "timestamp", Instant.now()
        );
        return ResponseEntity.ok(ApiResponse.ok(status, "Serviço operacional"));
    }
}
