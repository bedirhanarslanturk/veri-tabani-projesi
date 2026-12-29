package com.otel.controller;

import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@Order(Ordered.HIGHEST_PRECEDENCE)
@RestControllerAdvice(assignableTypes = {AuthController.class, YonetimController.class})
public class HesapVeYonetimHatalari {
    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<?> istekHatasi(ResponseStatusException e) {
        return ResponseEntity.status(e.getStatusCode()).body(Map.of("hata", e.getReason()));
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<?> kimlikHatasi() {
        return ResponseEntity.badRequest().body(Map.of("hata", "Kayıt numarası tam sayı olmalı."));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<?> kayitHatasi(DataIntegrityViolationException e) {
        String mesaj = e instanceof DuplicateKeyException
                ? "Bu bilgilerle daha önce bir kayıt oluşturulmuş."
                : "Bağlantılı kayıtları kontrol edin. Kullanılan kayıtlar silinemez.";
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("hata", mesaj));
    }
}
