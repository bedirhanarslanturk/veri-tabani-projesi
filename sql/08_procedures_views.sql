USE otel_savunma2;

CREATE VIEW v_aktif_konaklama_ozeti AS
SELECT k.konaklama_id, r.rezervasyon_id, CONCAT(m.ad,' ',m.soyad) AS misafir_adi,
       o.oda_id, o.oda_numarasi, ot.tip_adi AS oda_tipi, r.giris_tarihi, r.cikis_tarihi,
       k.gercek_giris_zamani, k.gercek_cikis_zamani, CONCAT(p.ad,' ',p.soyad) AS islemi_acan_personel
FROM Konaklama k
JOIN Rezervasyon r ON r.rezervasyon_id=k.rezervasyon_id
JOIN Misafir m ON m.misafir_id=r.misafir_id
JOIN Oda o ON o.oda_id=r.oda_id
JOIN OdaTipi ot ON ot.oda_tipi_id=o.oda_tipi_id
JOIN Personel p ON p.personel_id=k.personel_id
WHERE k.gercek_cikis_zamani IS NULL;

CREATE VIEW v_bugun_giris_cikis AS
SELECT r.rezervasyon_id, k.konaklama_id, CONCAT(m.ad,' ',m.soyad) AS misafir_adi,
       o.oda_id, o.oda_numarasi, r.giris_tarihi, r.cikis_tarihi, r.durum,
       CASE WHEN r.giris_tarihi=CURDATE() THEN 'Giriş' ELSE 'Çıkış' END AS islem
FROM Rezervasyon r
JOIN Misafir m ON m.misafir_id=r.misafir_id
JOIN Oda o ON o.oda_id=r.oda_id
LEFT JOIN Konaklama k ON k.rezervasyon_id=r.rezervasyon_id
WHERE r.durum <> 'iptal' AND (r.giris_tarihi=CURDATE() OR r.cikis_tarihi=CURDATE());

CREATE VIEW v_oda_durumu AS
SELECT o.oda_id, o.oda_numarasi, o.kat, ot.oda_tipi_id, ot.tip_adi, ot.kapasite, o.durum,
       t.durum AS temizlik_durumu, t.tarih AS son_temizlik_tarihi
FROM Oda o
JOIN OdaTipi ot ON o.oda_tipi_id=ot.oda_tipi_id
LEFT JOIN TemizlikKaydi t ON t.temizlik_id = (
    SELECT tk.temizlik_id FROM TemizlikKaydi tk WHERE tk.oda_id=o.oda_id
    ORDER BY tk.tarih DESC, tk.temizlik_id DESC LIMIT 1
);

DELIMITER //

-- Çıkış günü yeni bir misafir gelebilir. Fiyat, aralığın ilk gecesine aittir.
CREATE PROCEDURE sp_musait_odalari_getir(IN p_giris DATE, IN p_cikis DATE, IN p_oda_tipi_id INT)
BEGIN
    IF p_giris IS NULL OR p_cikis IS NULL OR DATEDIFF(p_cikis,p_giris) IS NULL
       OR DATEDIFF(p_cikis,p_giris) NOT BETWEEN 1 AND 365 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama 1 ile 365 gece arasında olmalı.';
    END IF;
    SELECT o.oda_id, o.oda_numarasi, o.kat, ot.oda_tipi_id, ot.tip_adi, ot.kapasite,
           COALESCE((
              SELECT sf.gecelik_fiyat FROM SezonFiyati sf
              WHERE sf.oda_tipi_id=o.oda_tipi_id AND p_giris BETWEEN sf.baslangic_tarihi AND sf.bitis_tarihi
              ORDER BY sf.baslangic_tarihi DESC, sf.sezon_fiyat_id DESC LIMIT 1
           ),ot.temel_fiyat) AS gecelik_fiyat
    FROM Oda o JOIN OdaTipi ot ON o.oda_tipi_id=ot.oda_tipi_id
    WHERE o.durum <> 'bakimda'
      AND (p_oda_tipi_id IS NULL OR o.oda_tipi_id=p_oda_tipi_id)
      AND NOT EXISTS (
          SELECT 1 FROM Rezervasyon r
          WHERE r.oda_id=o.oda_id AND r.durum IN ('beklemede','onayli')
            AND r.giris_tarihi < p_cikis AND r.cikis_tarihi > p_giris
      )
    ORDER BY o.oda_numarasi;
END //

-- Fatura ekranı ve çıkış işlemi aynı hesaplamayı kullanır.
-- Açık hesapta çıkış adayı, kapanan hesapta kayıtlı çıkış esas alınır.
-- Giriş ve çıkış aynı takvim günündeyse bir gece ücretlendirilir.
CREATE PROCEDURE sp_konaklama_hesapla(
    IN p_id INT, IN p_cikis_adayi DATETIME, OUT p_gece_sayisi INT, OUT p_oda DECIMAL(16,2),
    OUT p_hizmet DECIMAL(16,2), OUT p_odenen DECIMAL(16,2)
)
BEGIN
    DECLARE v_tip INT;
    DECLARE v_gece DATE;
    DECLARE v_cikis DATE;
    DECLARE v_temel DECIMAL(10,2);
    DECLARE v_fiyat DECIMAL(10,2);

    SELECT ot.oda_tipi_id, DATE(k.gercek_giris_zamani),
           DATE(COALESCE(k.gercek_cikis_zamani, p_cikis_adayi)), ot.temel_fiyat
    INTO v_tip, v_gece, v_cikis, v_temel
    FROM Konaklama k
    JOIN Rezervasyon r ON r.rezervasyon_id=k.rezervasyon_id
    JOIN Oda o ON o.oda_id=r.oda_id
    JOIN OdaTipi ot ON ot.oda_tipi_id=o.oda_tipi_id
    WHERE k.konaklama_id=p_id;
    IF v_tip IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama kaydı bulunamadı.';
    END IF;

    IF v_cikis = v_gece THEN
        SET v_cikis = DATE_ADD(v_gece, INTERVAL 1 DAY);
    END IF;
    SET p_gece_sayisi=DATEDIFF(v_cikis,v_gece);
    IF p_gece_sayisi IS NULL OR p_gece_sayisi NOT BETWEEN 1 AND 365 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama tarihleri geçersiz.';
    END IF;
    SET p_oda=0;
    WHILE v_gece < v_cikis DO
        SET v_fiyat=(
            SELECT gecelik_fiyat FROM SezonFiyati
            WHERE oda_tipi_id=v_tip AND v_gece BETWEEN baslangic_tarihi AND bitis_tarihi
            ORDER BY baslangic_tarihi DESC, sezon_fiyat_id DESC LIMIT 1
        );
        SET p_oda=p_oda + COALESCE(v_fiyat,v_temel);
        SET v_gece=DATE_ADD(v_gece,INTERVAL 1 DAY);
    END WHILE;

    SELECT COALESCE(SUM(kh.adet * eh.birim_fiyat),0) INTO p_hizmet
    FROM KonaklamaHizmeti kh
    JOIN EkHizmet eh ON eh.ek_hizmet_id=kh.ek_hizmet_id
    WHERE kh.konaklama_id=p_id;
    SELECT COALESCE(SUM(tutar),0) INTO p_odenen FROM Odeme WHERE konaklama_id=p_id;
END //

CREATE PROCEDURE sp_konaklama_toplam_tutar(IN p_konaklama_id INT)
BEGIN
    DECLARE v_gece INT;
    DECLARE v_oda DECIMAL(16,2);
    DECLARE v_hizmet DECIMAL(16,2);
    DECLARE v_odenen DECIMAL(16,2);
    CALL sp_konaklama_hesapla(p_konaklama_id,CURRENT_TIMESTAMP,v_gece,v_oda,v_hizmet,v_odenen);

    SELECT p_konaklama_id AS konaklama_id, v_gece AS gece_sayisi,
           v_oda AS oda_toplam, v_hizmet AS ek_hizmet_toplam,
           v_oda+v_hizmet AS genel_toplam, v_odenen AS odenen_tutar,
           v_oda+v_hizmet-v_odenen AS kalan_tutar;
END //

-- Rezervasyonlar planlanan girişe, konaklamalar fiili girişe, tahsilat ödemeye göre sayılır.
-- Doluluk, ay içindeki onaylı ve tamamlanan oda-gecelerin toplam kapasiteye oranıdır.
CREATE PROCEDURE sp_aylik_rapor(IN p_yil INT, IN p_ay INT)
BEGIN
    DECLARE v_bas DATE;
    DECLARE v_son DATE;
    DECLARE v_kapasite INT;
    IF p_yil IS NULL OR p_yil NOT BETWEEN 1000 AND 9998 OR p_ay IS NULL OR p_ay NOT BETWEEN 1 AND 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Yıl veya ay geçersiz.';
    END IF;
    SET v_bas=STR_TO_DATE(CONCAT(p_yil,'-',LPAD(p_ay,2,'0'),'-01'),'%Y-%m-%d');
    SET v_son=DATE_ADD(v_bas,INTERVAL 1 MONTH);
    SELECT COUNT(*)*DATEDIFF(v_son,v_bas) INTO v_kapasite FROM Oda;
    SELECT p_yil AS yil, p_ay AS ay,
        (SELECT COUNT(*) FROM Rezervasyon WHERE giris_tarihi>=v_bas AND giris_tarihi<v_son) AS rezervasyon_sayisi,
        (SELECT COUNT(*) FROM Rezervasyon WHERE giris_tarihi>=v_bas AND giris_tarihi<v_son AND durum='iptal') AS iptal_sayisi,
        (SELECT COUNT(*) FROM Konaklama WHERE gercek_giris_zamani>=v_bas AND gercek_giris_zamani<v_son) AS konaklama_sayisi,
        (SELECT COUNT(*) FROM Odeme WHERE tarih>=v_bas AND tarih<v_son) AS odeme_sayisi,
        (SELECT COALESCE(SUM(tutar),0.00) FROM Odeme WHERE tarih>=v_bas AND tarih<v_son) AS toplam_gelir,
        (SELECT COALESCE(ROUND(100 * SUM(DATEDIFF(LEAST(cikis_tarihi,v_son),GREATEST(giris_tarihi,v_bas)))
                                     / NULLIF(v_kapasite,0),2),0.00)
         FROM Rezervasyon WHERE durum IN ('onayli','tamamlandi') AND giris_tarihi<v_son AND cikis_tarihi>v_bas
        ) AS doluluk_orani;
END //

DELIMITER ;
