package com.otel.controller;

import java.sql.SQLException;
import java.util.Map;
import org.springframework.dao.*;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.transaction.CannotCreateTransactionException;
import org.springframework.web.bind.annotation.*;

@RestControllerAdvice
public class ApiHatalari {
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<?> gecersizIstek() {
        return hata(400,"Alanları, sayıları ve tarihleri kontrol edin.");
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<?> dogrulama(IllegalArgumentException e) { return hata(400,e.getMessage()); }

    @ExceptionHandler({DataAccessException.class, CannotCreateTransactionException.class})
    public ResponseEntity<?> veritabaniHatasi(Exception e) {
        if (e instanceof EmptyResultDataAccessException) return hata(404,"Kayıt bulunamadı.");
        for (Throwable neden=e; neden!=null; neden=neden.getCause()) {
            if (neden instanceof SQLException sql) {
                if ("45000".equals(sql.getSQLState())) return hata(409,sql.getMessage());
                if (sql.getErrorCode()==1062) return hata(409,"Bu kayıt zaten mevcut.");
                if (sql.getErrorCode()==1452 || sql.getErrorCode()==1451) return hata(409,"Bağlı kayıtları ve ID değerlerini kontrol edin.");
                if (sql.getErrorCode()==3819) return hata(400,"Alan değerleri tablo kurallarına uymuyor.");
            }
        }
        return hata(503,"MySQL bağlantısını ve savunma şemasını kontrol edin.");
    }

    private ResponseEntity<?> hata(int kod, String mesaj) {
        return ResponseEntity.status(kod).body(Map.of("hata",mesaj));
    }
}
