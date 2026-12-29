package com.otel.repository;

import com.otel.entity.YeniRezervasyon;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Repository
public class RezervasyonRepository {
    private static final String LISTE = """
        SELECT r.rezervasyon_id, r.misafir_id, r.oda_id, o.oda_numarasi, r.giris_tarihi, r.cikis_tarihi,
               r.kisi_sayisi, r.durum, k.konaklama_id, k.gercek_giris_zamani, k.gercek_cikis_zamani
        FROM Rezervasyon r JOIN Oda o ON r.oda_id = o.oda_id
        LEFT JOIN Konaklama k ON r.rezervasyon_id = k.rezervasyon_id
        """;

    private final JdbcTemplate jdbc;

    public RezervasyonRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Map<String, Object>> tumRezervasyonlar() {
        return jdbc.queryForList(LISTE + " ORDER BY r.rezervasyon_id DESC");
    }

    public int misafirId(String kullaniciAdi) {
        return jdbc.queryForObject("""
                SELECT misafir_id FROM Kullanici
                WHERE kullanici_adi=? AND rol='misafir' AND misafir_id IS NOT NULL
                """, Integer.class, kullaniciAdi);
    }

    public List<Map<String, Object>> misafirRezervasyonlari(int misafirId) {
        return jdbc.queryForList(LISTE + " WHERE r.misafir_id=? ORDER BY r.rezervasyon_id DESC", misafirId);
    }

    public void ekle(int misafirId, YeniRezervasyon istek) {
        // Çakışma kontrolü ve gecelerin ayrılması aynı INSERT'in tetikleyicisinde yapılır.
        jdbc.update("""
                INSERT INTO Rezervasyon (misafir_id,oda_id,giris_tarihi,cikis_tarihi,kisi_sayisi,durum)
                VALUES (?,?,?,?,?,'onayli')
                """, misafirId, istek.odaId(), istek.girisTarihi(), istek.cikisTarihi(), istek.kisiSayisi());
    }

    public boolean iptal(int rezervasyonId, int misafirId) {
        return jdbc.update("""
                UPDATE Rezervasyon SET durum='iptal' WHERE rezervasyon_id=? AND misafir_id=?
                  AND giris_tarihi>=CURRENT_DATE AND durum IN ('beklemede','onayli')
                """, rezervasyonId, misafirId) == 1;
    }

    public List<Map<String, Object>> odaTipleri() {
        return jdbc.queryForList("SELECT * FROM OdaTipi ORDER BY oda_tipi_id");
    }

    public List<Map<String, Object>> hizmetler() {
        return jdbc.queryForList("SELECT * FROM EkHizmet ORDER BY ek_hizmet_id");
    }

    public List<Map<String, Object>> musaitOdalar(LocalDate giris, LocalDate cikis, Integer odaTipiId) {
        return jdbc.queryForList("CALL sp_musait_odalari_getir(?,?,?)", giris, cikis, odaTipiId);
    }
}
