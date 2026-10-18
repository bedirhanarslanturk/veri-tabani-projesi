# Hastane Otomasyonu - Tablolar

POLIKLINIK (poliklinik_id PK, poliklinik_adi)

DOKTOR (doktor_id PK, ad, soyad, unvan, uzmanlik, poliklinik_id FK)

SERVIS (servis_id PK, servis_adi, poliklinik_id FK)

HEMSIRE (hemsire_id PK, ad, soyad, servis_id FK)

HASTA (hasta_id PK, tc_no, ad, soyad, dogum_tarihi, telefon)

LABORATUVAR (lab_id PK, lab_adi)

TAHLIL (tahlil_id PK, tahlil_adi, ucret, lab_id FK)

MUAYENE (muayene_id PK, hasta_id FK, poliklinik_id FK, tarih)

TAHLIL_ISTEGI (istek_id PK, hasta_id FK, tahlil_id FK, doktor_id FK, tarih)
