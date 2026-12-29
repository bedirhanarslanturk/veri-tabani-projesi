package com.otel.service;

import com.otel.entity.YonetimKaynagi;
import com.otel.repository.YonetimRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class YonetimService {
    private final YonetimRepository repository;

    public YonetimService(YonetimRepository repository) {
        this.repository = repository;
    }

    public List<Map<String, Object>> listele(String yol) {
        return repository.listele(kaynak(yol));
    }

    public Map<String, Object> ekle(String yol, Map<String, String> istek) {
        var k = kaynak(yol);
        int id = repository.ekle(k, dogrula(k, istek, null));
        return Map.of("mesaj", "Kayıt oluşturuldu.", k.anahtar, id);
    }

    public void guncelle(String yol, int id, Map<String, String> istek) {
        var k = kaynak(yol);
        if (repository.guncelle(k, id, dogrula(k, istek, id)) == 0) throw bulunamadi();
    }

    @Transactional
    public void sil(String yol, int id) {
        var k = kaynak(yol);
        if (k == YonetimKaynagi.PERSONEL && repository.personelHesabiVar(id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Kullanıcı hesabına bağlı personel silinemez.");
        }
        if (k == YonetimKaynagi.ODA_TIPI && repository.sezonFiyatiVar(id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Önce bu oda tipinin sezon fiyatlarını kaldırın.");
        }
        if (repository.sil(k, id) == 0) throw bulunamadi();
    }

    private static YonetimKaynagi kaynak(String yol) {
        for (var k : YonetimKaynagi.values()) {
            if (k.yol.equals(yol)) return k;
        }
        throw bulunamadi();
    }

    private static Map<String, Object> dogrula(YonetimKaynagi k, Map<String, String> istek, Integer id) {
        for (String alan : istek.keySet()) {
            if (k.alanlar.contains(alan)) continue;
            if (id != null && alan.equals(k.anahtar) && id.toString().equals(istek.get(alan))) continue;
            throw gecersiz("Tanımsız alan veya değiştirilemeyen kayıt numarası.");
        }
        Map<String, Object> degerler = new HashMap<>();
        for (String alan : k.alanlar) {
            String ham = istek.get(alan);
            String deger = ham == null ? "" : ham.strip();
            if (alan.equals("aciklama") && deger.isEmpty()) {
                degerler.put(alan, null);
                continue;
            }
            if (alan.equals("durum") && ham == null && id == null) deger = "musait";
            if (deger.isEmpty()) throw gecersiz("Gerekli alanı doldurun (" + alan + ").");
            try {
                degerler.put(alan, alanDegeri(alan, deger));
            } catch (NumberFormatException | DateTimeParseException e) {
                throw gecersiz("Alan biçimi hatalı (" + alan + ").");
            }
        }
        if (k == YonetimKaynagi.SEZON_FIYATI) {
            LocalDate baslangic = (LocalDate) degerler.get("baslangic_tarihi");
            LocalDate bitis = (LocalDate) degerler.get("bitis_tarihi");
            if (bitis.isBefore(baslangic)) throw gecersiz("Sezon bitişi başlangıçtan önce olamaz.");
        }
        return degerler;
    }

    private static Object alanDegeri(String alan, String deger) {
        return switch (alan) {
            case "kat" -> Integer.parseInt(deger);
            case "oda_tipi_id", "kapasite" -> {
                int sayi = Integer.parseInt(deger);
                if (sayi < 1) throw gecersiz("Pozitif bir tam sayı girin (" + alan + ").");
                yield sayi;
            }
            case "temel_fiyat", "gecelik_fiyat", "birim_fiyat" -> {
                BigDecimal tutar = new BigDecimal(deger);
                if (tutar.signum() <= 0 || tutar.scale() > 2 || tutar.compareTo(new BigDecimal("99999999.99")) > 0) {
                    throw gecersiz("Fiyat pozitif, en fazla sekiz basamaklı ve iki ondalıklı olmalı.");
                }
                yield tutar;
            }
            case "baslangic_tarihi", "bitis_tarihi", "ise_giris_tarihi" -> {
                LocalDate tarih = LocalDate.parse(deger);
                if (tarih.getYear() < 1000 || tarih.getYear() > 9999) throw gecersiz("Geçersiz tarih.");
                yield tarih;
            }
            case "durum" -> secim(deger, Set.of("musait", "dolu", "temizlikte", "bakimda"));
            case "gorev" -> secim(deger, Set.of("resepsiyon", "kat_gorevlisi", "yonetici"));
            case "oda_numarasi" -> uzunluk(deger, 10);
            case "ad", "soyad", "tip_adi" -> uzunluk(deger, 50);
            case "hizmet_adi" -> uzunluk(deger, 100);
            case "aciklama" -> uzunluk(deger, 16000);
            default -> throw gecersiz("Geçersiz alan.");
        };
    }

    private static String uzunluk(String deger, int sinir) {
        if (deger.length() > sinir) throw gecersiz("En fazla " + sinir + " karakter girilebilir.");
        return deger;
    }

    private static String secim(String deger, Set<String> izinli) {
        if (!izinli.contains(deger)) throw gecersiz("Geçersiz seçim.");
        return deger;
    }

    private static ResponseStatusException bulunamadi() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "Kayıt bulunamadı.");
    }

    private static ResponseStatusException gecersiz(String mesaj) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, mesaj);
    }
}
