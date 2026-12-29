-- İlk kurulum içindir. Var olan veritabanının üzerine yazılmaz.
CREATE DATABASE otel_savunma2
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_turkish_ci;

USE otel_savunma2;

CREATE TABLE OdaTipi (
    oda_tipi_id INT AUTO_INCREMENT PRIMARY KEY,
    tip_adi VARCHAR(50) NOT NULL,
    kapasite INT NOT NULL,
    aciklama TEXT NULL,
    temel_fiyat DECIMAL(10,2) NOT NULL,
    CHECK (kapasite > 0 AND temel_fiyat > 0)
) ENGINE=InnoDB;

CREATE TABLE Oda (
    oda_id INT AUTO_INCREMENT PRIMARY KEY,
    oda_numarasi VARCHAR(10) NOT NULL UNIQUE,
    kat INT NOT NULL,
    oda_tipi_id INT NOT NULL,
    durum ENUM('musait', 'dolu', 'temizlikte', 'bakimda') NOT NULL DEFAULT 'musait',
    CONSTRAINT fk_oda_tipi FOREIGN KEY (oda_tipi_id)
        REFERENCES OdaTipi(oda_tipi_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE SezonFiyati (
    sezon_fiyat_id INT AUTO_INCREMENT PRIMARY KEY,
    oda_tipi_id INT NOT NULL,
    baslangic_tarihi DATE NOT NULL,
    bitis_tarihi DATE NOT NULL,
    gecelik_fiyat DECIMAL(10,2) NOT NULL,
    CHECK (bitis_tarihi >= baslangic_tarihi AND gecelik_fiyat > 0),
    CONSTRAINT fk_sezon_oda_tipi FOREIGN KEY (oda_tipi_id)
        REFERENCES OdaTipi(oda_tipi_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Personel (
    personel_id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    gorev ENUM('resepsiyon', 'kat_gorevlisi', 'yonetici') NOT NULL,
    ise_giris_tarihi DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Misafir (
    misafir_id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    tc_pasaport_no VARCHAR(20) NOT NULL UNIQUE,
    telefon VARCHAR(20) NOT NULL,
    eposta VARCHAR(100) NOT NULL UNIQUE,
    dogum_tarihi DATE NULL
) ENGINE=InnoDB;

CREATE TABLE Kullanici (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_adi VARCHAR(50) NOT NULL UNIQUE,
    sifre_hash VARCHAR(255) NOT NULL,
    rol ENUM('misafir', 'resepsiyon', 'yonetici') NOT NULL,
    misafir_id INT NULL UNIQUE,
    personel_id INT NULL UNIQUE,
    CONSTRAINT fk_kullanici_misafir FOREIGN KEY (misafir_id)
        REFERENCES Misafir(misafir_id)
        ON DELETE SET NULL,
    CONSTRAINT fk_kullanici_personel FOREIGN KEY (personel_id)
        REFERENCES Personel(personel_id)
        ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Rezervasyon (
    rezervasyon_id INT AUTO_INCREMENT PRIMARY KEY,
    misafir_id INT NOT NULL,
    oda_id INT NOT NULL,
    giris_tarihi DATE NOT NULL,
    cikis_tarihi DATE NOT NULL,
    kisi_sayisi INT NOT NULL,
    durum ENUM('beklemede', 'onayli', 'iptal', 'tamamlandi') NOT NULL DEFAULT 'beklemede',
    olusturma_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (kisi_sayisi > 0 AND DATEDIFF(cikis_tarihi, giris_tarihi) BETWEEN 1 AND 365),
    CONSTRAINT fk_rez_misafir FOREIGN KEY (misafir_id)
        REFERENCES Misafir(misafir_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_rez_oda FOREIGN KEY (oda_id)
        REFERENCES Oda(oda_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Aynı oda ve gece için InnoDB yalnızca bir işlemde anahtar oluşturabilir.
-- Giriş günü dahil, çıkış günü hariç. Anahtarları rezervasyon tetikleyicileri yönetir.
CREATE TABLE AktifOdaGecesi (
    oda_id INT NOT NULL,
    gece DATE NOT NULL,
    PRIMARY KEY (oda_id, gece),
    CONSTRAINT fk_aktif_gece_oda FOREIGN KEY (oda_id) REFERENCES Oda(oda_id)
) ENGINE=InnoDB;

CREATE TABLE Konaklama (
    konaklama_id INT AUTO_INCREMENT PRIMARY KEY,
    rezervasyon_id INT NOT NULL UNIQUE,
    gercek_giris_zamani DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    gercek_cikis_zamani DATETIME NULL,
    CHECK (gercek_cikis_zamani IS NULL OR gercek_cikis_zamani > gercek_giris_zamani),
    personel_id INT NOT NULL,
    CONSTRAINT fk_konak_rez FOREIGN KEY (rezervasyon_id)
        REFERENCES Rezervasyon(rezervasyon_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_konak_personel FOREIGN KEY (personel_id)
        REFERENCES Personel(personel_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE EkHizmet (
    ek_hizmet_id INT AUTO_INCREMENT PRIMARY KEY,
    hizmet_adi VARCHAR(100) NOT NULL UNIQUE,
    birim_fiyat DECIMAL(10,2) NOT NULL CHECK (birim_fiyat >= 0)
) ENGINE=InnoDB;

CREATE TABLE KonaklamaHizmeti (
    konaklama_hizmet_id INT AUTO_INCREMENT PRIMARY KEY,
    konaklama_id INT NOT NULL,
    ek_hizmet_id INT NOT NULL,
    adet INT NOT NULL DEFAULT 1 CHECK (adet > 0),
    tarih DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_kh_konaklama FOREIGN KEY (konaklama_id)
        REFERENCES Konaklama(konaklama_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_kh_hizmet FOREIGN KEY (ek_hizmet_id)
        REFERENCES EkHizmet(ek_hizmet_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Odeme (
    odeme_id INT AUTO_INCREMENT PRIMARY KEY,
    konaklama_id INT NOT NULL,
    tutar DECIMAL(10,2) NOT NULL CHECK (tutar > 0),
    odeme_turu ENUM('nakit', 'kredi_karti', 'havale') NOT NULL,
    tarih DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_odeme_konaklama FOREIGN KEY (konaklama_id)
        REFERENCES Konaklama(konaklama_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE TemizlikKaydi (
    temizlik_id INT AUTO_INCREMENT PRIMARY KEY,
    oda_id INT NOT NULL,
    personel_id INT NOT NULL,
    tarih DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    durum ENUM('bekliyor', 'devam_ediyor', 'tamamlandi') NOT NULL DEFAULT 'bekliyor',
    CONSTRAINT fk_temizlik_oda FOREIGN KEY (oda_id)
        REFERENCES Oda(oda_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_temizlik_personel FOREIGN KEY (personel_id)
        REFERENCES Personel(personel_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IslemLog (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    tablo_adi VARCHAR(50) NOT NULL,
    islem_turu ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    kayit_id INT NOT NULL,
    eski_veri TEXT NULL,
    yeni_veri TEXT NULL,
    islem_zamani DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
