package com.otel.controller;

import com.otel.service.YonetimService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/{kaynak:odalar|oda-tipleri|sezon-fiyatlari|ek-hizmetler|personel}")
public class YonetimController {
    private final YonetimService yonetim;

    public YonetimController(YonetimService yonetim) {
        this.yonetim = yonetim;
    }

    @GetMapping
    public List<Map<String, Object>> listele(@PathVariable String kaynak) {
        return yonetim.listele(kaynak);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> ekle(@PathVariable String kaynak, @RequestBody Map<String, String> istek) {
        return yonetim.ekle(kaynak, istek);
    }

    @PutMapping("/{id}")
    public Map<String, String> guncelle(@PathVariable String kaynak, @PathVariable int id,
                                       @RequestBody Map<String, String> istek) {
        yonetim.guncelle(kaynak, id, istek);
        return Map.of("mesaj", "Kayıt güncellendi.");
    }

    @DeleteMapping("/{id}")
    public Map<String, String> sil(@PathVariable String kaynak, @PathVariable int id) {
        yonetim.sil(kaynak, id);
        return Map.of("mesaj", "Kayıt silindi.");
    }
}
