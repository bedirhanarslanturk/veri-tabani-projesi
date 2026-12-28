package com.otel.repository;

import com.otel.entity.Kullanici;
import com.otel.entity.MisafirKaydi;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public class KullaniciRepository {
    private final JdbcTemplate jdbc;

    public KullaniciRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Optional<Kullanici> bul(String kullaniciAdi) {
        return jdbc.query("SELECT kullanici_adi, sifre_hash, rol FROM Kullanici WHERE kullanici_adi = ?",
                (rs, n) -> new Kullanici(rs.getString(1), rs.getString(2), rs.getString(3)),
                kullaniciAdi).stream().findFirst();
    }

    public boolean kullaniciVar() {
        return Boolean.TRUE.equals(jdbc.queryForObject("SELECT EXISTS(SELECT 1 FROM Kullanici)", Boolean.class));
    }

    public void ekle(Kullanici kullanici, Integer misafirId, Integer personelId) {
        jdbc.update("""
                INSERT INTO Kullanici (kullanici_adi, sifre_hash, rol, misafir_id, personel_id)
                VALUES (?, ?, ?, ?, ?)
                """, kullanici.kullaniciAdi(), kullanici.sifreHash(), kullanici.rol(), misafirId, personelId);
    }

    public int misafirEkle(MisafirKaydi misafir) {
        jdbc.update("""
                INSERT INTO Misafir (ad, soyad, tc_pasaport_no, telefon, eposta)
                VALUES (?, ?, ?, ?, ?)
                """, misafir.ad(), misafir.soyad(), misafir.tcPasaportNo(), misafir.telefon(), misafir.eposta());
        // Kayıt işlemi tek transaction içinde aynı MySQL bağlantısını kullanır.
        return jdbc.queryForObject("SELECT LAST_INSERT_ID()", Integer.class);
    }
}
