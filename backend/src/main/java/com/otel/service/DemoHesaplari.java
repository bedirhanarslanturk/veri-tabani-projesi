package com.otel.service;

import com.otel.entity.Kullanici;
import com.otel.repository.KullaniciRepository;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@ConditionalOnProperty(name = "otel.demo.enabled", havingValue = "true", matchIfMissing = true)
public class DemoHesaplari implements ApplicationRunner {
    private final KullaniciRepository kullanicilar;
    private final PasswordEncoder encoder;

    public DemoHesaplari(KullaniciRepository kullanicilar, PasswordEncoder encoder) {
        this.kullanicilar = kullanicilar;
        this.encoder = encoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        // Yalnızca boş yerel kurulumda çalışır. Mevcut parolalar değiştirilmez.
        if (kullanicilar.kullaniciVar()) return;
        kullanicilar.ekle(demo("admin", "yonetici"), null, 1);
        kullanicilar.ekle(demo("resepsiyon", "resepsiyon"), null, 2);
        kullanicilar.ekle(demo("misafir", "misafir"), 1, null);
    }

    private Kullanici demo(String ad, String rol) {
        return new Kullanici(ad, encoder.encode("OtelDemo!26"), rol);
    }
}
