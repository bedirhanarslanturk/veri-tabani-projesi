package com.otel.entity;

import java.util.List;

// SQL tanımlayıcıları istemciden alınmaz. Her kaynak kendi tablo ve alan adlarını tanımlar.
public enum YonetimKaynagi {
    ODA("odalar", "Oda", "oda_id", "oda_numarasi", "kat", "oda_tipi_id", "durum"),
    ODA_TIPI("oda-tipleri", "OdaTipi", "oda_tipi_id", "tip_adi", "kapasite", "aciklama", "temel_fiyat"),
    SEZON_FIYATI("sezon-fiyatlari", "SezonFiyati", "sezon_fiyat_id",
            "oda_tipi_id", "baslangic_tarihi", "bitis_tarihi", "gecelik_fiyat"),
    EK_HIZMET("ek-hizmetler", "EkHizmet", "ek_hizmet_id", "hizmet_adi", "birim_fiyat"),
    PERSONEL("personel", "Personel", "personel_id", "ad", "soyad", "gorev", "ise_giris_tarihi");

    public final String yol;
    public final String tablo;
    public final String anahtar;
    public final List<String> alanlar;

    YonetimKaynagi(String yol, String tablo, String anahtar, String... alanlar) {
        this.yol = yol;
        this.tablo = tablo;
        this.anahtar = anahtar;
        this.alanlar = List.of(alanlar);
    }
}
