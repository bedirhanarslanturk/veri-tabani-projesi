package com.otel.entity;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.time.LocalDate;

public record YeniRezervasyon(
        @JsonProperty("misafir_id") Integer misafirId,
        @JsonProperty("oda_id") int odaId,
        @JsonProperty("giris_tarihi") LocalDate girisTarihi,
        @JsonProperty("cikis_tarihi") LocalDate cikisTarihi,
        @JsonProperty("kisi_sayisi") int kisiSayisi) {}
