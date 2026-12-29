package com.otel.controller;

import com.otel.entity.YeniRezervasyon;
import com.otel.service.RezervasyonService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class RezervasyonController {
    private final RezervasyonService servis;

    public RezervasyonController(RezervasyonService servis) {
        this.servis = servis;
    }

    @GetMapping("/resepsiyon/rezervasyonlar")
    public List<Map<String, Object>> listele() {
        return servis.listele();
    }

    @GetMapping("/misafir/rezervasyonlar")
    public List<Map<String, Object>> gecmis(Principal kullanici) {
        return servis.gecmis(kullanici.getName());
    }

    @PostMapping("/misafir/rezervasyonlar")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, String> kendiKaydi(@RequestBody YeniRezervasyon istek, Principal kullanici) {
        servis.kendiKaydi(kullanici.getName(), istek);
        return Map.of("mesaj", "Rezervasyon oluşturuldu.");
    }

    @PostMapping("/resepsiyon/rezervasyonlar")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, String> olustur(@RequestBody YeniRezervasyon istek) {
        servis.olustur(istek);
        return Map.of("mesaj", "Rezervasyon oluşturuldu.");
    }

    @DeleteMapping("/misafir/rezervasyonlar/{id}")
    public ResponseEntity<Map<String, String>> iptal(@PathVariable int id, Principal kullanici) {
        if (!servis.iptal(kullanici.getName(), id)) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Map.of("hata", "İptal edilebilir rezervasyon bulunamadı."));
        }
        return ResponseEntity.ok(Map.of("mesaj", "Rezervasyon iptal edildi."));
    }

    @GetMapping("/oda-tipleri")
    public List<Map<String, Object>> tipler() {
        return servis.odaTipleri();
    }

    @GetMapping("/hizmetler")
    public List<Map<String, Object>> hizmetler() {
        return servis.hizmetler();
    }

    @GetMapping("/musait-odalar")
    public List<Map<String, Object>> ara(@RequestParam LocalDate giris, @RequestParam LocalDate cikis,
                                         @RequestParam(required = false) Integer odaTipiId) {
        return servis.musaitOdalar(giris, cikis, odaTipiId);
    }
}
