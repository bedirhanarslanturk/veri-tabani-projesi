USE otel_savunma2;

DELIMITER //

-- İşlemin tamamını bu prosedür yönetir. CALL ayrı bir işlem içine alınmaz.
CREATE PROCEDURE sp_checkout_islemi(
    IN p_konaklama_id INT,
    IN p_odeme_tutar DECIMAL(20,6),
    IN p_odeme_turu VARCHAR(40),
    IN p_cikis_zamani DATETIME
)
BEGIN
    DECLARE v_rezervasyon INT;
    DECLARE v_durum VARCHAR(20);
    DECLARE v_giris DATETIME;
    DECLARE v_cikis DATETIME;
    DECLARE v_gece INT;
    DECLARE v_oda DECIMAL(16,2);
    DECLARE v_hizmet DECIMAL(16,2);
    DECLARE v_odenen DECIMAL(16,2);
    DECLARE v_bakiye DECIMAL(16,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT k.rezervasyon_id,r.durum,k.gercek_giris_zamani,k.gercek_cikis_zamani
    INTO v_rezervasyon,v_durum,v_giris,v_cikis
    FROM Konaklama k JOIN Rezervasyon r ON r.rezervasyon_id=k.rezervasyon_id
    WHERE k.konaklama_id=p_konaklama_id FOR UPDATE;

    IF v_rezervasyon IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama kaydı bulunamadı.';
    END IF;
    IF v_cikis IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bu konaklama için çıkış zaten yapılmış.';
    END IF;
    IF v_durum <> 'onayli' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Çıkış için onaylı rezervasyon gerekiyor.';
    END IF;
    IF p_cikis_zamani IS NULL OR p_cikis_zamani <= v_giris THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Çıkış zamanı girişten sonra olmalı.';
    END IF;

    CALL sp_konaklama_hesapla(p_konaklama_id,p_cikis_zamani,v_gece,v_oda,v_hizmet,v_odenen);
    SET v_bakiye=v_oda+v_hizmet-v_odenen;

    -- İlk UPDATE oda durumunu tetikleyiciyle temizlikte yapar.
    -- İkinci UPDATE geceleri serbest bırakır ve IslemLog kaydı üretir.
    UPDATE Konaklama SET gercek_cikis_zamani=p_cikis_zamani
    WHERE konaklama_id=p_konaklama_id;
    UPDATE Rezervasyon SET durum='tamamlandi' WHERE rezervasyon_id=v_rezervasyon;

    -- Hatalı tahsilat, yukarıdaki değişiklikler ile tetikleyici sonuçlarını da geri alır.
    IF p_odeme_tutar IS NULL OR p_odeme_tutar <= 0 OR p_odeme_tutar > 99999999.99
       OR p_odeme_tutar <> v_bakiye THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ödeme tutarı kalan borçla eşleşmiyor.';
    END IF;
    IF p_odeme_turu IS NULL OR CAST(p_odeme_turu AS BINARY) NOT IN ('nakit','kredi_karti','havale') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Geçersiz ödeme türü.';
    END IF;
    INSERT INTO Odeme(konaklama_id,tutar,odeme_turu,tarih)
    VALUES(p_konaklama_id,v_bakiye,p_odeme_turu,p_cikis_zamani);

    COMMIT;
END //

DELIMITER ;
