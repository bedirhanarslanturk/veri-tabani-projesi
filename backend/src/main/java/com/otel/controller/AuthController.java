package com.otel.controller;

import com.otel.security.JwtService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final JwtService jwtService;

    public AuthController(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @PostMapping("/login")
    public ResponseEntity> login(@RequestBody Map<String, String> body) {
        String username = body.getOrDefault("username", "admin");
        String role = body.getOrDefault("role", "ADMIN");
        String token = jwtService.generateToken(username, role);
        return ResponseEntity.ok(Map.of(
                "username", username,
                "role", role,
                "token", token
        ));
    }
}
