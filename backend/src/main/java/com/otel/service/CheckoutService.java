package com.otel.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;

@Service
public class CheckoutService {

    private final JdbcTemplate jdbcTemplate;

    public CheckoutService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Transactional
    public Map<String, Object> checkoutYap(Integer rezervasyonId, String odemeYontemi) {
        jdbcTemplate.update("CALL sp_checkout_rezervasyon(?, ?)", rezervasyonId, odemeYontemi);
        return Map.of(
                "rezervasyon_id", rezervasyonId,
                "odeme_yontemi", odemeYontemi,
                "durum", "tamamlandi"
        );
    }
}
