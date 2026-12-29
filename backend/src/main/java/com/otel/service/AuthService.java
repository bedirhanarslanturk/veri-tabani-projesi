package com.otel.service;

import com.otel.entity.Kullanici;
import com.otel.entity.MisafirKaydi;
import com.otel.repository.KullaniciRepository;
import com.otel.security.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Service
public class AuthService {
    private final KullaniciRepository kullanicilar;
    private final PasswordEncoder encoder;
    private final JwtService jwt;
    private final String bosHesapOzeti;

    public AuthService(KullaniciRepository kullanicilar, PasswordEncoder encoder, JwtService jwt) {
        this.kullanicilar = kullanicilar;
        this.encoder = encoder;
        this.jwt = jwt;
        this.bosHesapOzeti = encoder.encode(UUID.randomUUID().toString());
    }

    public Map<String, String> giris(String username, String password) {
        var hata = new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Kullanıcı adı veya parola hatalı.");
        if (username == null || username.isBlank() || username.length() > 50
                || password == null || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw hata;
        }
        var kullanici = kullanicilar.bul(username.strip());
        // Bilinmeyen bir hesapta da BCrypt kontrolü yap, aynı hatayı döndür.
        String ozet = kullanici.map(Kullanici::sifreHash).orElse(bosHesapOzeti);
        if (!encoder.matches(password, ozet) || kullanici.isEmpty()) throw hata;
        return oturum(kullanici.get());
    }

    @Transactional
    public Map<String, String> kayit(String username, String password, String ad, String soyad,
                                     String tc, String telefon, String eposta) {
        String adKodu = metin(username, 50, "Kullanıcı adı");
        if (!adKodu.matches("[\\p{L}\\p{N}_.@-]{3,50}")) {
            throw gecersiz("Kullanıcı adında 3–50 harf, rakam veya . _ @ - karakteri kullanın.");
        }
        if (password == null || password.isBlank() || password.length() < 8
                || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw gecersiz("Parola en az 8 karakter ve en fazla 72 UTF-8 baytı olmalı.");
        }
        var misafir = new MisafirKaydi(metin(ad, 50, "Ad"), metin(soyad, 50, "Soyad"),
                metin(tc, 20, "TC veya pasaport numarası"), metin(telefon, 20, "Telefon"),
                metin(eposta, 100, "E-posta"));
        if (!misafir.eposta().matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")) {
            throw gecersiz("Geçerli bir e-posta adresi girin.");
        }
        if (!misafir.telefon().matches("(?=.*\\d)[0-9+() -]{7,20}")) {
            throw gecersiz("Geçerli bir telefon numarası girin.");
        }
        // Rol ve misafir kimliği yalnızca sunucuda belirlenir.
        var kullanici = new Kullanici(adKodu, encoder.encode(password), "misafir");
        int id = kullanicilar.misafirEkle(misafir);
        kullanicilar.ekle(kullanici, id, null);
        var cevap = new HashMap<>(oturum(kullanici));
        cevap.put("mesaj", "Misafir hesabınız oluşturuldu.");
        return cevap;
    }

    private Map<String, String> oturum(Kullanici kullanici) {
        String rol = kullanici.yetki();
        String ad = kullanici.kullaniciAdi();
        return Map.of("username", ad, "role", rol, "token", jwt.generateToken(ad, rol));
    }

    private static String metin(String deger, int uzunluk, String etiket) {
        if (deger == null || deger.isBlank() || deger.strip().length() > uzunluk) {
            throw gecersiz(etiket + " alanı zorunludur ve en fazla " + uzunluk + " karakter olabilir.");
        }
        return deger.strip();
    }

    private static ResponseStatusException gecersiz(String mesaj) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, mesaj);
    }
}
