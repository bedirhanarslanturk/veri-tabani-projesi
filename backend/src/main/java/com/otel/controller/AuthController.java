package com.otel.controller;

import com.otel.service.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService auth;

    public AuthController(AuthService auth) {
        this.auth = auth;
    }

    public record Giris(String username, String password) {}
    public record Kayit(String username, String password, String ad, String soyad,
                        String tc_pasaport_no, String telefon, String eposta) {}

    @PostMapping("/login")
    public Map<String, String> login(@RequestBody Giris giris) {
        return auth.giris(giris.username(), giris.password());
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, String> register(@RequestBody Kayit kayit) {
        return auth.kayit(kayit.username(), kayit.password(), kayit.ad(), kayit.soyad(),
                kayit.tc_pasaport_no(), kayit.telefon(), kayit.eposta());
    }
}
