package com.otel.controller;

import com.otel.service.CheckoutService;
import java.math.BigDecimal;
import java.security.Principal;
import java.util.*;
import com.otel.service.KonaklamaService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class KonaklamaController {
    private final KonaklamaService servis;
    private final CheckoutService odeme;

    public KonaklamaController(KonaklamaService servis, CheckoutService odeme) {
        this.servis = servis;
        this.odeme = odeme;
    }

    public record Giris(int rezervasyon_id) {}
    public record Hizmet(int konaklama_id, int ek_hizmet_id, int adet) {}
    public record Odeme(int konaklama_id, BigDecimal odeme_tutar, String odeme_turu) {}

    @GetMapping("/resepsiyon/aktif")
    public List<Map<String,Object>> aktif() {
        return servis.aktif();
    }

    @GetMapping("/resepsiyon/bugun")
    public List<Map<String,Object>> bugun() {
        return servis.bugun();
    }

    @GetMapping("/resepsiyon/odalar")
    public List<Map<String,Object>> odalar() {
        return servis.odalar();
    }

    @GetMapping("/resepsiyon/loglar")
    public List<Map<String,Object>> loglar() {
        return servis.loglar();
    }

    @PostMapping("/resepsiyon/checkin")
    public Map<String,String> giris(@RequestBody Giris r, Principal p) {
        servis.giris(r.rezervasyon_id(), p.getName());
        return Map.of("mesaj","Giriş yapıldı. Oda durumu dolu olarak güncellendi.");
    }

    @PostMapping("/resepsiyon/hizmet")
    public Map<String,String> hizmet(@RequestBody Hizmet h) {
        servis.hizmetEkle(h.konaklama_id(),h.ek_hizmet_id(),h.adet());
        return Map.of("mesaj","Hizmet konaklama hesabına eklendi.");
    }

    @GetMapping("/resepsiyon/hesap/{id}")
    public Map<String,Object> hesap(@PathVariable int id) { return odeme.hesap(id); }

    @PostMapping("/resepsiyon/checkout")
    public Map<String,String> cikis(@RequestBody Odeme o) {
        odeme.checkoutYap(o.konaklama_id(),o.odeme_tutar(),o.odeme_turu());
        return Map.of("mesaj","Ödeme alındı. Çıkış tamamlandı ve oda temizliğe ayrıldı.");
    }

    @GetMapping("/admin/rapor")
    public Map<String,Object> rapor(@RequestParam int yil,@RequestParam int ay) {
        return servis.rapor(yil, ay);
    }
}
