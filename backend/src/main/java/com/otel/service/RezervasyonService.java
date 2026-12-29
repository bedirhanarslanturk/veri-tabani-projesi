package com.otel.service;

import com.otel.entity.YeniRezervasyon;
import com.otel.repository.RezervasyonRepository;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
@PreAuthorize("isAuthenticated()")
public class RezervasyonService {
    private final RezervasyonRepository repository;

    public RezervasyonService(RezervasyonRepository repository) {
        this.repository = repository;
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'RESEPSIYONIST')")
    public List<Map<String, Object>> listele() {
        return repository.tumRezervasyonlar();
    }

    @PreAuthorize("hasRole('MISAFIR') and #kullaniciAdi == authentication.name")
    public List<Map<String, Object>> gecmis(String kullaniciAdi) {
        return repository.misafirRezervasyonlari(repository.misafirId(kullaniciAdi));
    }

    @PreAuthorize("hasRole('MISAFIR') and #kullaniciAdi == authentication.name")
    public void kendiKaydi(String kullaniciAdi, YeniRezervasyon istek) {
        // Misafir kimliğini yalnızca doğrulanmış oturumun kullanıcı adından çöz.
        kaydet(repository.misafirId(kullaniciAdi), istek);
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'RESEPSIYONIST')")
    public void olustur(YeniRezervasyon istek) {
        kaydet(istek.misafirId(), istek);
    }

    private void kaydet(Integer misafirId, YeniRezervasyon istek) {
        if (misafirId == null || misafirId < 1 || istek.odaId() < 1 || istek.kisiSayisi() < 1
                || istek.girisTarihi() == null || istek.cikisTarihi() == null
                || !istek.cikisTarihi().isAfter(istek.girisTarihi())
                || istek.girisTarihi().isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Geçerli ID, kişi sayısı ve bugünden başlayan bir tarih aralığı girin.");
        }
        repository.ekle(misafirId, istek);
    }

    @PreAuthorize("hasRole('MISAFIR') and #kullaniciAdi == authentication.name")
    public boolean iptal(String kullaniciAdi, int rezervasyonId) {
        return repository.iptal(rezervasyonId, repository.misafirId(kullaniciAdi));
    }

    public List<Map<String, Object>> odaTipleri() {
        return repository.odaTipleri();
    }

    public List<Map<String, Object>> hizmetler() {
        return repository.hizmetler();
    }

    public List<Map<String, Object>> musaitOdalar(LocalDate giris, LocalDate cikis, Integer odaTipiId) {
        return repository.musaitOdalar(giris, cikis, odaTipiId);
    }
}
