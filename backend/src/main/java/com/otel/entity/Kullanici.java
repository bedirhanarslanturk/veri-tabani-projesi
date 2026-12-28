package com.otel.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;

public record Kullanici(String kullaniciAdi, @JsonIgnore String sifreHash, String rol) {
    public String yetki() {
        return switch (rol) {
            case "yonetici" -> "ADMIN";
            case "resepsiyon" -> "RESEPSIYONIST";
            case "misafir" -> "MISAFIR";
            default -> throw new IllegalStateException("Tanımsız kullanıcı rolü.");
        };
    }
}
