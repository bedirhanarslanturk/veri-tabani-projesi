package com.otel.controller;

import com.otel.service.CheckoutService;
import java.math.BigDecimal;
import java.security.Principal;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class KonaklamaController {
    private final JdbcTemplate jdbc;
    private final CheckoutService servis;
    public KonaklamaController(JdbcTemplate jdbc, CheckoutService servis) {
        this.jdbc = jdbc;
        this.servis = servis;
    }

    public record Giris(int rezervasyon_id) {}
    public record Hizmet(int konaklama_id, int ek_hizmet_id, int adet) {}
    public record Odeme(int konaklama_id, BigDecimal odeme_tutar, String odeme_turu) {}

    @GetMapping("/resepsiyon/aktif")
    public List<Map<String,Object>> aktif() {
        return jdbc.queryForList("SELECT * FROM v_aktif_konaklama_ozeti ORDER BY konaklama_id");
    }

    @GetMapping("/resepsiyon/bugun")
    public List<Map<String,Object>> bugun() {
        return jdbc.queryForList("SELECT * FROM v_bugun_giris_cikis ORDER BY rezervasyon_id");
    }

    @GetMapping("/resepsiyon/odalar")
    public List<Map<String,Object>> odalar() {
        return jdbc.queryForList("SELECT * FROM v_oda_durumu ORDER BY oda_numarasi");
    }

    @GetMapping("/resepsiyon/loglar")
    public List<Map<String,Object>> loglar() {
        return jdbc.queryForList("SELECT * FROM IslemLog ORDER BY log_id DESC LIMIT 20");
    }

    @PostMapping("/resepsiyon/checkin")
    public Map<String,String> giris(@RequestBody Giris r, Principal p) {
        Integer personel = jdbc.queryForObject("SELECT personel_id FROM Kullanici WHERE kullanici_adi=?",Integer.class,p.getName());
        jdbc.update("INSERT INTO Konaklama(rezervasyon_id,personel_id) VALUES(?,?)",r.rezervasyon_id(),personel);
        return Map.of("mesaj","Giriş yapıldı. Oda durumu dolu olarak güncellendi.");
    }

    @PostMapping("/resepsiyon/hizmet")
    public Map<String,String> hizmet(@RequestBody Hizmet h) {
        servis.hizmetEkle(h.konaklama_id(),h.ek_hizmet_id(),h.adet());
        return Map.of("mesaj","Hizmet konaklama hesabına eklendi.");
    }

    @GetMapping("/resepsiyon/hesap/{id}")
    public Map<String,Object> hesap(@PathVariable int id) { return servis.hesap(id); }

    @PostMapping("/resepsiyon/checkout")
    public Map<String,String> cikis(@RequestBody Odeme o) {
        if (o.odeme_tutar()==null || o.odeme_tutar().scale()>2)
            throw new IllegalArgumentException("Tutarı en fazla iki ondalık basamakla girin.");
        servis.checkoutYap(o.konaklama_id(),o.odeme_tutar(),o.odeme_turu());
        return Map.of("mesaj","Ödeme alındı. Çıkış tamamlandı ve oda temizliğe ayrıldı.");
    }

    @GetMapping("/admin/rapor")
    public Map<String,Object> rapor(@RequestParam int yil,@RequestParam int ay) {
        return jdbc.queryForMap("CALL sp_aylik_rapor(?,?)",yil,ay);
    }
}
