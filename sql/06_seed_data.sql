use otel_yonetim;

-- oda tipleri
insert into OdaTipi (tip_adi, kapasite, aciklama, temel_fiyat) values
('Standart Tek Kişilik', 1, 'Tek kişilik yatak, klima, wi-fi', 1200.00),
('Standart Çift Kişilik', 2, 'Çift kişilik yatak, balkonlu', 1850.00),
('Aile Odası', 4, 'İki odalı geniş aile süiti', 2900.00),
('Deluxe Suit', 2, 'Deniz manzaralı, jakuzili suit', 4200.00);

-- odalar
insert into Oda (oda_numarasi, kat, oda_tipi_id, durum) values
('101', 1, 1, 'musait'),
('102', 1, 1, 'musait'),
('201', 2, 2, 'musait'),
('202', 2, 2, 'bakimda'),
('301', 3, 3, 'musait'),
('401', 4, 4, 'musait');

-- sezon fiyatlari
insert into SezonFiyati (oda_tipi_id, baslangic_tarihi, bitis_tarihi, gecelik_fiyat) values
(2, '2026-06-01', '2026-08-31', 2400.00),
(3, '2026-06-01', '2026-08-31', 3600.00),
(4, '2026-06-01', '2026-08-31', 5100.00);

-- personel
insert into Personel (ad, soyad, gorev, ise_giris_tarihi) values
('Ahmet', 'Yılmaz', 'yonetici', '2024-03-15'),
('Zeynep', 'Kaya', 'resepsiyon', '2025-01-10'),
('Mehmet', 'Demir', 'kat_gorevlisi', '2025-04-01'),
('Elif', 'Şahin', 'kat_gorevlisi', '2025-06-20');

-- misafirler
insert into Misafir (ad, soyad, tc_pasaport_no, telefon, eposta, dogum_tarihi) values
('Can', 'Öztürk', '12345678901', '05321112233', 'can.ozturk@mail.com', '1995-05-12'),
('Selin', 'Aydın', '23456789012', '05432223344', 'selin.aydin@mail.com', '1998-09-23'),
('Burak', 'Çelik', '34567890123', '05553334455', 'burak.celik@mail.com', '1991-11-04'),
('Merve', 'Arslan', '45678901234', '05054445566', 'merve.arslan@mail.com', '2000-02-18');

-- kullanicilar
insert into Kullanici (kullanici_adi, sifre_hash, rol, misafir_id, personel_id) values
('admin_ahmet', 'hash_123456', 'yonetici', null, 1),
('resp_zeynep', 'hash_654321', 'resepsiyon', null, 2),
('can_ozturk', 'hash_112233', 'misafir', 1, null),
('selin_aydin', 'hash_445566', 'misafir', 2, null);

-- rezervasyonlar
insert into Rezervasyon (misafir_id, oda_id, giris_tarihi, cikis_tarihi, kisi_sayisi, durum) values
(1, 3, '2026-12-15', '2026-12-18', 2, 'onayli'),
(2, 5, '2026-12-16', '2026-12-20', 3, 'beklemede'),
(3, 1, '2026-12-10', '2026-12-13', 1, 'tamamlandi'),
(4, 6, '2026-12-22', '2026-12-25', 2, 'iptal');

-- trigger test: bekleyen rezervasyonu onaylarsak 301 nolu oda otomatik 'dolu' olur
update Rezervasyon set durum = 'onayli' where rezervasyon_id = 2;

-- konaklamalar
insert into Konaklama (rezervasyon_id, gercek_giris_zamani, gercek_cikis_zamani, personel_id) values
(1, '2026-12-15 14:10:00', null, 2),
(3, '2026-12-10 15:00:00', null, 2);

-- trigger test: 3. rezervasyonun cikisini girince 101 nolu oda otomatik 'temizlikte' olur
update Konaklama set gercek_cikis_zamani = '2026-12-13 11:30:00' where konaklama_id = 2;

-- ek hizmetler
insert into EkHizmet (hizmet_adi, birim_fiyat) values
('Açık Büfe Kahvaltı', 250.00),
('Havaalanı Transferi', 750.00),
('Spa & Masaj', 900.00),
('Oda Servisi', 320.00);

-- konaklama hizmetleri
insert into KonaklamaHizmeti (konaklama_id, ek_hizmet_id, adet) values
(1, 1, 2),
(1, 3, 1),
(2, 2, 1);

-- odemeler
insert into Odeme (konaklama_id, tutar, odeme_turu) values
(1, 3000.00, 'kredi_karti'),
(2, 4350.00, 'nakit');

-- temizlik kayitlari
insert into TemizlikKaydi (oda_id, personel_id, durum) values
(1, 3, 'devam_ediyor'),
(4, 4, 'bekliyor');
