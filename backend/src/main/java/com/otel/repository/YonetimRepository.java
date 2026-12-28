package com.otel.repository;

import com.otel.entity.YonetimKaynagi;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Repository
public class YonetimRepository {
    private final NamedParameterJdbcTemplate jdbc;

    public YonetimRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Map<String, Object>> listele(YonetimKaynagi k) {
        String sql = "SELECT " + k.anahtar + ", " + String.join(", ", k.alanlar)
                + " FROM " + k.tablo + " ORDER BY " + k.anahtar + " DESC";
        return jdbc.queryForList(sql, Map.of());
    }

    public int ekle(YonetimKaynagi k, Map<String, Object> degerler) {
        String parametreler = k.alanlar.stream().map(a -> ":" + a).collect(Collectors.joining(", "));
        String sql = "INSERT INTO " + k.tablo + " (" + String.join(", ", k.alanlar)
                + ") VALUES (" + parametreler + ")";
        var anahtar = new GeneratedKeyHolder();
        jdbc.update(sql, new MapSqlParameterSource(degerler), anahtar, new String[]{k.anahtar});
        return anahtar.getKey().intValue();
    }

    public int guncelle(YonetimKaynagi k, int id, Map<String, Object> degerler) {
        String atamalar = k.alanlar.stream().map(a -> a + " = :" + a).collect(Collectors.joining(", "));
        String sql = "UPDATE " + k.tablo + " SET " + atamalar + " WHERE " + k.anahtar + " = :id";
        return jdbc.update(sql, new MapSqlParameterSource(degerler).addValue("id", id));
    }

    public int sil(YonetimKaynagi k, int id) {
        return jdbc.update("DELETE FROM " + k.tablo + " WHERE " + k.anahtar + " = :id", Map.of("id", id));
    }

    public boolean personelHesabiVar(int id) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
                "SELECT EXISTS(SELECT 1 FROM Kullanici WHERE personel_id = :id)",
                Map.of("id", id), Boolean.class));
    }

    public boolean sezonFiyatiVar(int id) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
                "SELECT EXISTS(SELECT 1 FROM SezonFiyati WHERE oda_tipi_id = :id)",
                Map.of("id", id), Boolean.class));
    }
}
