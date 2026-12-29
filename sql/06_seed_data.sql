USE otel_savunma2;

-- Bu dosya yalnızca ilk kurulumda 05'ten sonra çalıştırılır.
SET @bugun = CURDATE();
START TRANSACTION;

INSERT INTO OdaTipi(oda_tipi_id,tip_adi,kapasite,aciklama,temel_fiyat) VALUES
(1,'Standart Tek Kişilik',1,'Tek yatak, klima',1200.00),
(2,'Standart Çift Kişilik',2,'Çift yatak, balkon',1850.00),
(3,'Aile Odası',4,'İki odalı aile süiti',2900.00),
(4,'Deluxe Suit',2,'Deniz manzarası, jakuzi',4200.00);

INSERT INTO Oda(oda_id,oda_numarasi,kat,oda_tipi_id,durum) VALUES
(1,'101',1,1,'musait'), (2,'102',1,1,'musait'),
(3,'201',2,2,'musait'), (4,'202',2,2,'bakimda'),
(5,'301',3,3,'musait'), (6,'401',4,4,'musait'),
(7,'103',1,1,'musait'), (8,'104',1,1,'musait'), (9,'105',1,1,'musait'),
(10,'203',2,2,'musait'), (11,'204',2,2,'musait'), (12,'205',2,2,'musait'),
(13,'302',3,3,'musait'), (14,'303',3,3,'musait'),
(15,'304',3,3,'musait'), (16,'305',3,3,'musait'),
(17,'402',4,4,'musait'), (18,'403',4,4,'musait'),
(19,'404',4,4,'musait'), (20,'405',4,4,'musait');

-- Konaklama 1'in ilk gecesi temel fiyattan, ikincisi sezon fiyatından hesaplanır.
INSERT INTO SezonFiyati(oda_tipi_id,baslangic_tarihi,bitis_tarihi,gecelik_fiyat) VALUES
(2,@bugun - INTERVAL 1 DAY,@bugun + INTERVAL 29 DAY,2400.00),
(3,@bugun + INTERVAL 7 DAY,@bugun + INTERVAL 60 DAY,3600.00),
(4,@bugun + INTERVAL 7 DAY,@bugun + INTERVAL 60 DAY,5100.00);

INSERT INTO Personel(personel_id,ad,soyad,gorev,ise_giris_tarihi) VALUES
(1,'Ahmet','Yılmaz','yonetici',@bugun - INTERVAL 3 YEAR),
(2,'Zeynep','Kaya','resepsiyon',@bugun - INTERVAL 2 YEAR),
(3,'Mehmet','Demir','kat_gorevlisi',@bugun - INTERVAL 1 YEAR),
(4,'Elif','Şahin','kat_gorevlisi',@bugun - INTERVAL 1 YEAR);

INSERT INTO Misafir(misafir_id,ad,soyad,tc_pasaport_no,telefon,eposta,dogum_tarihi) VALUES
(1,'Can','Öztürk','DEMO0001','00000000001','can@example.test','1995-05-12'),
(2,'Selin','Aydın','DEMO0002','00000000002','selin@example.test','1998-09-23'),
(3,'Burak','Çelik','DEMO0003','00000000003','burak@example.test','1991-11-04'),
(4,'Merve','Arslan','DEMO0004','00000000004','merve@example.test','2000-02-18'),
(5,'Bora','Sezer','DEMO0005','00000000005','bora@example.test','1996-06-21'),
(6,'İdil','Toprak','DEMO0006','00000000006','idil@example.test','1992-03-10'),
(7,'Ayla','Uysal','DEMO0007','00000000007','ayla@example.test','1985-10-18'),
(8,'Cem','Kurt','DEMO0008','00000000008','cem@example.test','1988-12-22');

-- Kullanici kayıtlarını uygulama ilk açılışta oluşturur.
INSERT INTO Rezervasyon(rezervasyon_id,misafir_id,oda_id,giris_tarihi,cikis_tarihi,kisi_sayisi,durum,olusturma_tarihi) VALUES
(1,1,3,@bugun - INTERVAL 2 DAY,@bugun,2,'onayli',@bugun - INTERVAL 8 DAY),
(2,2,5,@bugun - INTERVAL 1 DAY,@bugun + INTERVAL 1 DAY,3,'onayli',@bugun - INTERVAL 7 DAY),
(3,3,2,@bugun,@bugun + INTERVAL 2 DAY,1,'onayli',@bugun - INTERVAL 5 DAY),
(4,4,6,@bugun,@bugun + INTERVAL 3 DAY,2,'onayli',@bugun - INTERVAL 4 DAY),
(5,5,8,@bugun - INTERVAL 3 DAY,@bugun - INTERVAL 1 DAY,1,'tamamlandi',@bugun - INTERVAL 9 DAY),
(6,6,9,@bugun - INTERVAL 1 DAY,@bugun,1,'tamamlandi',@bugun - INTERVAL 8 DAY),
(7,7,7,@bugun - INTERVAL 1 DAY,@bugun,1,'onayli',@bugun - INTERVAL 3 DAY),
(8,8,10,@bugun + INTERVAL 1 DAY,@bugun + INTERVAL 3 DAY,2,'beklemede',@bugun);

INSERT INTO Konaklama(konaklama_id,rezervasyon_id,gercek_giris_zamani,gercek_cikis_zamani,personel_id) VALUES
(1,1,TIMESTAMP(@bugun - INTERVAL 2 DAY,'14:10:00'),NULL,2),
(2,2,TIMESTAMP(@bugun - INTERVAL 1 DAY,'15:00:00'),NULL,2),
(3,5,TIMESTAMP(@bugun - INTERVAL 3 DAY,'14:00:00'),TIMESTAMP(@bugun - INTERVAL 1 DAY,'11:00:00'),2),
(4,6,TIMESTAMP(@bugun - INTERVAL 1 DAY,'15:30:00'),@bugun,2),
(5,7,TIMESTAMP(@bugun - INTERVAL 1 DAY,'16:00:00'),NULL,2);

INSERT INTO EkHizmet(ek_hizmet_id,hizmet_adi,birim_fiyat) VALUES
(1,'Açık Büfe Kahvaltı',250.00),(2,'Havaalanı Transferi',750.00),
(3,'Spa ve Masaj',900.00),(4,'Oda Servisi',320.00);

INSERT INTO KonaklamaHizmeti(konaklama_id,ek_hizmet_id,adet,tarih) VALUES
(1,1,2,TIMESTAMP(@bugun - INTERVAL 1 DAY,'08:00:00')),
(1,3,1,TIMESTAMP(@bugun - INTERVAL 1 DAY,'16:00:00')),
(2,2,1,TIMESTAMP(@bugun - INTERVAL 1 DAY,'15:00:00'));

INSERT INTO Odeme(konaklama_id,tutar,odeme_turu,tarih) VALUES
(2,1000.00,'kredi_karti',TIMESTAMP(@bugun - INTERVAL 1 DAY,'15:20:00')),
(3,2400.00,'havale',TIMESTAMP(@bugun - INTERVAL 1 DAY,'11:00:00')),
(4,1200.00,'nakit',@bugun);

INSERT INTO TemizlikKaydi(oda_id,personel_id,tarih,durum) VALUES
(1,3,TIMESTAMP(@bugun - INTERVAL 1 DAY,'10:00:00'),'devam_ediyor'),
(1,3,TIMESTAMP(@bugun - INTERVAL 1 DAY,'10:30:00'),'tamamlandi'),
(8,4,TIMESTAMP(@bugun - INTERVAL 1 DAY,'11:40:00'),'tamamlandi'),
(9,3,@bugun,'bekliyor');
UPDATE Oda SET durum='temizlikte' WHERE oda_id=9;
COMMIT;
