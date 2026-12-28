package com.otel.controller;

import java.security.Principal;
import java.time.LocalDate;
import java.util.*;
import org.springframework.http.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class RezervasyonController {
    private final JdbcTemplate jdbc;
    public RezervasyonController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public record YeniRezervasyon(Integer misafir_id, int oda_id, LocalDate giris_tarihi,
                                 LocalDate cikis_tarihi, int kisi_sayisi) {}

    private static final String LISTE = """
        SELECT r.rezervasyon_id, r.misafir_id, r.oda_id, o.oda_numarasi, r.giris_tarihi, r.cikis_tarihi,
               r.kisi_sayisi, r.durum, k.konaklama_id, k.gercek_giris_zamani, k.gercek_cikis_zamani
        FROM Rezervasyon r JOIN Oda o ON r.oda_id = o.oda_id
        LEFT JOIN Konaklama k ON r.rezervasyon_id = k.rezervasyon_id
        """;

    @GetMapping("/resepsiyon/rezervasyonlar")
    public List<Map<String, Object>> listele() {
        return jdbc.queryForList(LISTE + " ORDER BY r.rezervasyon_id DESC");
    }

    private int misafir(Principal p) {
        return jdbc.queryForObject("SELECT misafir_id FROM Kullanici WHERE kullanici_adi=? AND rol='misafir'",
                Integer.class, p.getName());
    }

    @GetMapping("/misafir/rezervasyonlar")
    public List<Map<String,Object>> gecmis(Principal p) {
        return jdbc.queryForList(LISTE + " WHERE r.misafir_id=? ORDER BY r.rezervasyon_id DESC", misafir(p));
    }

    @PostMapping("/misafir/rezervasyonlar")
    public ResponseEntity<?> kendiKaydi(@RequestBody YeniRezervasyon r, Principal p) {
        return kaydet(r, misafir(p));
    }

    @PostMapping("/resepsiyon/rezervasyonlar")
    public ResponseEntity<?> olustur(@RequestBody YeniRezervasyon r) {
        return kaydet(r, r.misafir_id());
    }

    private ResponseEntity<?> kaydet(YeniRezervasyon r, Integer misafirId) {
        if (misafirId == null || misafirId < 1 || r.oda_id() < 1 || r.kisi_sayisi() < 1 ||
            r.giris_tarihi() == null || r.cikis_tarihi() == null || !r.cikis_tarihi().isAfter(r.giris_tarihi())
            || r.giris_tarihi().isBefore(LocalDate.now())) {
            return ResponseEntity.badRequest().body(Map.of("hata","Geçerli ID, kişi sayısı ve bugünden başlayan bir tarih aralığı girin."));
        }
        // Oda ve geceler aynı SQL ifadesinin tetikleyicisi içinde ayrılır.
        jdbc.update("""
            INSERT INTO Rezervasyon (misafir_id,oda_id,giris_tarihi,cikis_tarihi,kisi_sayisi,durum)
            VALUES (?,?,?,?,?,'onayli')
            """, misafirId, r.oda_id(), r.giris_tarihi(), r.cikis_tarihi(), r.kisi_sayisi());
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("mesaj","Rezervasyon oluşturuldu."));
    }

    @DeleteMapping("/misafir/rezervasyonlar/{id}")
    public ResponseEntity<?> iptal(@PathVariable int id, Principal p) {
        int n = jdbc.update("""
            UPDATE Rezervasyon SET durum='iptal' WHERE rezervasyon_id=? AND misafir_id=?
              AND giris_tarihi>=CURRENT_DATE AND durum IN ('beklemede','onayli')
            """,id,misafir(p));
        if (n == 0) return ResponseEntity.status(409).body(Map.of("hata","İptal edilebilir rezervasyon bulunamadı."));
        return ResponseEntity.ok(Map.of("mesaj","Rezervasyon iptal edildi."));
    }

    @GetMapping("/oda-tipleri")
    public List<Map<String,Object>> tipler() { return jdbc.queryForList("SELECT * FROM OdaTipi ORDER BY oda_tipi_id"); }

    @GetMapping("/hizmetler")
    public List<Map<String,Object>> hizmetler() { return jdbc.queryForList("SELECT * FROM EkHizmet ORDER BY ek_hizmet_id"); }

    @GetMapping("/musait-odalar")
    public List<Map<String,Object>> ara(@RequestParam LocalDate giris, @RequestParam LocalDate cikis,
            @RequestParam(required=false) Integer odaTipiId) {
        return jdbc.queryForList("CALL sp_musait_odalari_getir(?,?,?)",giris,cikis,odaTipiId);
    }
}
