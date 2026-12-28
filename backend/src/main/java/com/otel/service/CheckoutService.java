package com.otel.service;

import java.math.BigDecimal;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CheckoutService {
    private final JdbcTemplate jdbc;

    public CheckoutService(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    // İşlemi prosedür yönetir. Spring'de ikinci bir transaction başlatılmaz.
    public void checkoutYap(int konaklamaId, BigDecimal tutar, String tur) {
        jdbc.update("CALL sp_checkout_islemi(?,?,?,CURRENT_TIMESTAMP)", konaklamaId, tutar, tur);
    }

    @Transactional(readOnly = true)
    public Map<String,Object> hesap(int id) {
        Map<String,Object> hesap = new LinkedHashMap<>(jdbc.queryForMap("""
            SELECT k.konaklama_id,k.gercek_cikis_zamani,o.oda_numarasi,o.durum oda_durumu,
                   r.durum rezervasyon_durumu,
                   (SELECT COUNT(*) FROM Odeme p WHERE p.konaklama_id=k.konaklama_id) odeme_sayisi,
                   (SELECT COUNT(*) FROM IslemLog l WHERE
                    (l.tablo_adi='Rezervasyon' AND l.kayit_id=r.rezervasyon_id)
                    OR (l.tablo_adi='Odeme' AND l.kayit_id IN
                        (SELECT p.odeme_id FROM Odeme p WHERE p.konaklama_id=k.konaklama_id))) log_sayisi
            FROM Konaklama k JOIN Rezervasyon r ON r.rezervasyon_id=k.rezervasyon_id
            JOIN Oda o ON o.oda_id=r.oda_id WHERE k.konaklama_id=?
            """,id));
        hesap.putAll(jdbc.queryForMap("CALL sp_konaklama_toplam_tutar(?)",id));
        return hesap;
    }

    @Transactional
    public void hizmetEkle(int id, int hizmet, int adet) {
        if (adet < 1 || adet > 1000) throw new IllegalArgumentException("Adet 1 ile 1000 arasında olmalı.");
        var acik = jdbc.queryForList("SELECT konaklama_id FROM Konaklama WHERE konaklama_id=? AND gercek_cikis_zamani IS NULL FOR UPDATE",id);
        if (acik.isEmpty()) throw new IllegalArgumentException("Açık konaklama bulunamadı.");
        jdbc.update("INSERT INTO KonaklamaHizmeti(konaklama_id,ek_hizmet_id,adet) VALUES(?,?,?)",id,hizmet,adet);
    }
}
