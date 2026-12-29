USE otel_savunma2;

DELIMITER //

-- Aynı oda için eşzamanlı işlemler sıraya girer. Birleşik anahtar,
-- iki işlem de aynı geceyi istediğinde ikinci kaydı da engeller.
CREATE PROCEDURE sp_geceleri_ayir(
    IN p_oda INT, IN p_giris DATE, IN p_cikis DATE, IN p_kisi INT
)
BEGIN
    DECLARE v_gece DATE;
    DECLARE v_durum VARCHAR(20);
    DECLARE v_tip INT;
    DECLARE v_kapasite INT;
    DECLARE EXIT HANDLER FOR 1062
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rezervasyon çakışması. Bu tarihlerde oda dolu.';

    IF p_giris IS NULL OR p_cikis IS NULL OR DATEDIFF(p_cikis,p_giris) IS NULL
       OR DATEDIFF(p_cikis,p_giris) NOT BETWEEN 1 AND 365 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama 1 ile 365 gece arasında olmalı.';
    END IF;
    SELECT durum, oda_tipi_id INTO v_durum, v_tip FROM Oda WHERE oda_id = p_oda FOR UPDATE;
    IF v_tip IS NULL OR v_durum = 'bakimda' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Oda bulunamadı veya bakımda.';
    END IF;
    SELECT kapasite INTO v_kapasite FROM OdaTipi WHERE oda_tipi_id = v_tip;
    IF p_kisi IS NULL OR p_kisi < 1 OR p_kisi > v_kapasite THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kişi sayısı oda kapasitesine uygun değil.';
    END IF;

    SET v_gece = p_giris;
    WHILE v_gece < p_cikis DO
        INSERT INTO AktifOdaGecesi(oda_id, gece) VALUES(p_oda, v_gece);
        SET v_gece = DATE_ADD(v_gece, INTERVAL 1 DAY);
    END WHILE;
END //

CREATE TRIGGER trg_rez_before_insert BEFORE INSERT ON Rezervasyon
FOR EACH ROW
BEGIN
    IF NEW.durum IN ('beklemede','onayli') THEN
        CALL sp_geceleri_ayir(NEW.oda_id, NEW.giris_tarihi, NEW.cikis_tarihi, NEW.kisi_sayisi);
    END IF;
END //

CREATE TRIGGER trg_rez_before_update BEFORE UPDATE ON Rezervasyon
FOR EACH ROW
BEGIN
    IF (NEW.durum <> 'onayli' OR NEW.oda_id <> OLD.oda_id OR NEW.misafir_id <> OLD.misafir_id)
       AND EXISTS (SELECT 1 FROM Konaklama WHERE rezervasyon_id = OLD.rezervasyon_id
                   AND gercek_cikis_zamani IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Önce açık konaklamanın çıkışını yapın.';
    END IF;

    IF OLD.durum IN ('beklemede','onayli') THEN
        DELETE FROM AktifOdaGecesi
        WHERE oda_id = OLD.oda_id AND gece >= OLD.giris_tarihi AND gece < OLD.cikis_tarihi;
    END IF;
    -- Yeni aralık çakışırsa InnoDB eski gecelerin silinmesini de geri alır.
    IF NEW.durum IN ('beklemede','onayli') THEN
        CALL sp_geceleri_ayir(NEW.oda_id, NEW.giris_tarihi, NEW.cikis_tarihi, NEW.kisi_sayisi);
    END IF;
END //

CREATE TRIGGER trg_rez_after_insert AFTER INSERT ON Rezervasyon
FOR EACH ROW
BEGIN
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,yeni_veri)
    VALUES('Rezervasyon','INSERT',NEW.rezervasyon_id,
           JSON_OBJECT('oda_id',NEW.oda_id,'misafir_id',NEW.misafir_id,'durum',NEW.durum,
                       'giris',NEW.giris_tarihi,'cikis',NEW.cikis_tarihi,'kisi',NEW.kisi_sayisi));
END //

CREATE TRIGGER trg_rez_after_update AFTER UPDATE ON Rezervasyon
FOR EACH ROW
BEGIN
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,eski_veri,yeni_veri)
    VALUES('Rezervasyon','UPDATE',NEW.rezervasyon_id,
           JSON_OBJECT('oda_id',OLD.oda_id,'misafir_id',OLD.misafir_id,'durum',OLD.durum,
                       'giris',OLD.giris_tarihi,'cikis',OLD.cikis_tarihi,'kisi',OLD.kisi_sayisi),
           JSON_OBJECT('oda_id',NEW.oda_id,'misafir_id',NEW.misafir_id,'durum',NEW.durum,
                       'giris',NEW.giris_tarihi,'cikis',NEW.cikis_tarihi,'kisi',NEW.kisi_sayisi));
END //

CREATE TRIGGER trg_rez_after_delete AFTER DELETE ON Rezervasyon
FOR EACH ROW
BEGIN
    IF OLD.durum IN ('beklemede','onayli') THEN
        DELETE FROM AktifOdaGecesi
        WHERE oda_id = OLD.oda_id AND gece >= OLD.giris_tarihi AND gece < OLD.cikis_tarihi;
    END IF;
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,eski_veri)
    VALUES('Rezervasyon','DELETE',OLD.rezervasyon_id,
           JSON_OBJECT('oda_id',OLD.oda_id,'misafir_id',OLD.misafir_id,'durum',OLD.durum,
                       'giris',OLD.giris_tarihi,'cikis',OLD.cikis_tarihi,'kisi',OLD.kisi_sayisi));
END //

-- Rezervasyon onayı fiziksel girişten farklıdır. Yalnızca fiili giriş odayı doldurur.
CREATE TRIGGER trg_konak_after_insert AFTER INSERT ON Konaklama
FOR EACH ROW
BEGIN
    DECLARE v_oda INT;
    IF NEW.gercek_cikis_zamani IS NULL THEN
        SELECT oda_id INTO v_oda FROM Rezervasyon
        WHERE rezervasyon_id = NEW.rezervasyon_id AND durum = 'onayli'
          AND giris_tarihi <= DATE(NEW.gercek_giris_zamani)
          AND cikis_tarihi > DATE(NEW.gercek_giris_zamani) FOR UPDATE;
        IF v_oda IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Giriş tarihi için onaylı rezervasyon bulunamadı.';
        END IF;
        UPDATE Oda SET durum = 'dolu' WHERE oda_id = v_oda AND durum = 'musait';
        IF ROW_COUNT() <> 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Oda henüz girişe hazır değil.';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_konak_after_update AFTER UPDATE ON Konaklama
FOR EACH ROW
BEGIN
    IF OLD.gercek_cikis_zamani IS NULL AND NEW.gercek_cikis_zamani IS NOT NULL THEN
        UPDATE Oda SET durum = 'temizlikte'
        WHERE oda_id = (SELECT oda_id FROM Rezervasyon WHERE rezervasyon_id = NEW.rezervasyon_id);
    END IF;
END //

CREATE TRIGGER trg_odeme_after_insert AFTER INSERT ON Odeme
FOR EACH ROW
BEGIN
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,yeni_veri)
    VALUES('Odeme','INSERT',NEW.odeme_id,
           JSON_OBJECT('konaklama_id',NEW.konaklama_id,'tutar',NEW.tutar,'tur',NEW.odeme_turu,'tarih',NEW.tarih));
END //

CREATE TRIGGER trg_odeme_after_update AFTER UPDATE ON Odeme
FOR EACH ROW
BEGIN
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,eski_veri,yeni_veri)
    VALUES('Odeme','UPDATE',NEW.odeme_id,
           JSON_OBJECT('konaklama_id',OLD.konaklama_id,'tutar',OLD.tutar,'tur',OLD.odeme_turu,'tarih',OLD.tarih),
           JSON_OBJECT('konaklama_id',NEW.konaklama_id,'tutar',NEW.tutar,'tur',NEW.odeme_turu,'tarih',NEW.tarih));
END //

CREATE TRIGGER trg_odeme_after_delete AFTER DELETE ON Odeme
FOR EACH ROW
BEGIN
    INSERT INTO IslemLog(tablo_adi,islem_turu,kayit_id,eski_veri)
    VALUES('Odeme','DELETE',OLD.odeme_id,
           JSON_OBJECT('konaklama_id',OLD.konaklama_id,'tutar',OLD.tutar,'tur',OLD.odeme_turu,'tarih',OLD.tarih));
END //

DELIMITER ;
