package com.otel.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/resepsiyon/rezervasyonlar")
public class RezervasyonController {

    private final JdbcTemplate jdbcTemplate;

    public RezervasyonController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping
    public List> listele() {
        return jdbcTemplate.queryForList(
                "SELECT rezervasyon_id, misafir_id, oda_id, giris_tarihi, cikis_tarihi, kisi_sayisi, durum " +
                "FROM Rezervasyon ORDER BY rezervasyon_id DESC LIMIT 100"
        );
    }

    @PostMapping
    public ResponseEntity<?> olustur(@RequestBody Map<String, Object> req) {
        Integer misafirId = Integer.valueOf(req.get("misafir_id").toString());
        Integer odaId = Integer.valueOf(req.get("oda_id").toString());
        String giris = req.get("giris_tarihi").toString();
        String cikis = req.get("cikis_tarihi").toString();
        Integer kisiSayisi = Integer.valueOf(req.getOrDefault("kisi_sayisi", 2).toString());

        Integer cakisma = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM Rezervasyon " +
                "WHERE oda_id = ? AND durum <> 'iptal' " +
                "AND NOT (cikis_tarihi <= ? OR giris_tarihi >= ?)",
                Integer.class,
                odaId, giris, cikis
        );

        if (cakisma != null && cakisma > 0) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Map.of("hata", "Secilen tarihlerde oda dolu (cakisma var)"));
        }

        jdbcTemplate.update(
                "INSERT INTO Rezervasyon (misafir_id, oda_id, giris_tarihi, cikis_tarihi, kisi_sayisi, durum) " +
                "VALUES (?, ?, ?, ?, ?, 'onayli')",
                misafirId, odaId, giris, cikis, kisiSayisi
        );

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of("mesaj", "Rezervasyon olusturuldu"));
    }
}
