package com.otel.service;

import com.otel.repository.KonaklamaRepository;
import java.util.List;
import java.util.Map;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@PreAuthorize("hasAnyRole('ADMIN', 'RESEPSIYONIST')")
public class KonaklamaService {
    private final KonaklamaRepository repository;

    public KonaklamaService(KonaklamaRepository repository) {
        this.repository = repository;
    }

    public List<Map<String,Object>> aktif() { return repository.aktif(); }
    public List<Map<String,Object>> bugun() { return repository.bugun(); }
    public List<Map<String,Object>> odalar() { return repository.odalar(); }
    public List<Map<String,Object>> loglar() { return repository.loglar(); }

    @PreAuthorize("hasRole('ADMIN')")
    public Map<String,Object> rapor(int yil, int ay) {
        return repository.rapor(yil, ay);
    }

    @Transactional
    public void giris(int rezervasyonId, String kullanici) {
        if (rezervasyonId < 1) throw new IllegalArgumentException("Geçerli bir rezervasyon seçin.");
        repository.giris(rezervasyonId, repository.personelId(kullanici));
    }

    @Transactional
    public void hizmetEkle(int id, int hizmet, int adet) {
        if (id < 1 || hizmet < 1) throw new IllegalArgumentException("Konaklama ve hizmet seçin.");
        if (adet < 1 || adet > 1000) throw new IllegalArgumentException("Adet 1 ile 1000 arasında olmalı.");
        if (!repository.acikHesabiKilitle(id)) throw new IllegalArgumentException("Açık konaklama bulunamadı.");
        repository.hizmetEkle(id, hizmet, adet);
    }
}
