package com.otel.repository;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class KonaklamaRepository {
    private final JdbcTemplate jdbc;

    public KonaklamaRepository(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public List<Map<String,Object>> aktif() {
        return jdbc.queryForList("SELECT * FROM v_aktif_konaklama_ozeti ORDER BY konaklama_id");
    }

    public List<Map<String,Object>> bugun() {
        return jdbc.queryForList("SELECT * FROM v_bugun_giris_cikis ORDER BY rezervasyon_id");
    }

    public List<Map<String,Object>> odalar() {
        return jdbc.queryForList("SELECT * FROM v_oda_durumu ORDER BY oda_numarasi");
    }

    public List<Map<String,Object>> loglar() {
        return jdbc.queryForList("SELECT * FROM IslemLog ORDER BY log_id DESC LIMIT 20");
    }

    public Map<String,Object> rapor(int yil, int ay) {
        return jdbc.queryForMap("CALL sp_aylik_rapor(?,?)",yil,ay);
    }

    public int personelId(String kullanici) {
        return jdbc.queryForObject("""
                SELECT personel_id FROM Kullanici
                WHERE kullanici_adi=? AND personel_id IS NOT NULL
                """, Integer.class, kullanici);
    }

    public void giris(int rezervasyonId, int personelId) {
        jdbc.update("INSERT INTO Konaklama(rezervasyon_id,personel_id) VALUES(?,?)",
                rezervasyonId, personelId);
    }

    public boolean acikHesabiKilitle(int id) {
        return !jdbc.queryForList("""
                SELECT konaklama_id FROM Konaklama
                WHERE konaklama_id=? AND gercek_cikis_zamani IS NULL FOR UPDATE
                """,Integer.class,id).isEmpty();
    }

    public void hizmetEkle(int id, int hizmet, int adet) {
        jdbc.update("INSERT INTO KonaklamaHizmeti(konaklama_id,ek_hizmet_id,adet) VALUES(?,?,?)",
                id, hizmet, adet);
    }

    public void cikis(int id, BigDecimal tutar, String tur) {
        jdbc.update("CALL sp_checkout_islemi(?,?,?,CURRENT_TIMESTAMP)", id, tutar, tur);
    }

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
}
