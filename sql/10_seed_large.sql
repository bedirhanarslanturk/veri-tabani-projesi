USE otel_yonetim;

SET @OLD_SQL_NOTES = @@SQL_NOTES, SQL_NOTES = 0;

-- 1) OdaTipi eksikse temel tipleri ekle
INSERT IGNORE INTO OdaTipi (oda_tipi_id, tip_adi, kapasite, temel_fiyat) VALUES
(1, 'Standart', 2, 2000.00),
(2, 'Deluxe', 3, 3200.00),
(3, 'Suite', 4, 5000.00),
(4, 'Aile', 4, 4200.00);

-- 2) 20 oda
INSERT IGNORE INTO Oda (oda_numarasi, kat, oda_tipi_id, durum) VALUES
('101', 1, 1, 'musait'), ('102', 1, 1, 'musait'), ('103', 1, 1, 'musait'), ('104', 1, 1, 'musait'), ('105', 1, 1, 'musait'),
('201', 2, 2, 'musait'), ('202', 2, 2, 'bakimda'), ('203', 2, 2, 'musait'), ('204', 2, 2, 'musait'), ('205', 2, 2, 'musait'),
('301', 3, 3, 'musait'), ('302', 3, 3, 'musait'), ('303', 3, 3, 'musait'), ('304', 3, 3, 'musait'), ('305', 3, 3, 'musait'),
('401', 4, 4, 'musait'), ('402', 4, 4, 'musait'), ('403', 4, 4, 'musait'), ('404', 4, 4, 'musait'), ('405', 4, 4, 'musait');

-- 3) 50 misafir (mevcut sayiyi 50'ye tamamlar)
SET @mevcut_misafir := (SELECT COUNT(*) FROM Misafir);
SET @eklenecek_misafir := GREATEST(0, 50 - @mevcut_misafir);

DELIMITER //
DROP PROCEDURE IF EXISTS sp_seed_misafir //
CREATE PROCEDURE sp_seed_misafir(IN p_adet INT)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_base INT DEFAULT 1;
    SELECT COALESCE(MAX(misafir_id), 0) + 1 INTO v_base FROM Misafir;

    WHILE i <= p_adet DO
        INSERT IGNORE INTO Misafir (ad, soyad, tc_pasaport_no, telefon, eposta, dogum_tarihi)
        VALUES (
            CONCAT('Misafir', v_base + i),
            CONCAT('Soyad', v_base + i),
            LPAD(CAST(90000000000 + v_base + i AS CHAR), 11, '0'),
            CONCAT('0530', LPAD(CAST(1000000 + v_base + i AS CHAR), 7, '0')),
            CONCAT('misafir', v_base + i, '@testotel.com'),
            DATE_SUB('1998-01-01', INTERVAL ((v_base + i) * 137) MOD 9000 DAY)
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL sp_seed_misafir(@eklenecek_misafir);
DROP PROCEDURE IF EXISTS sp_seed_misafir;

-- 4) Tekrar calistirmada 800'e cikmasin diye Rezervasyon'u sifirla ve 200 kayit bas
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Rezervasyon;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Rezervasyon (misafir_id, oda_id, giris_tarihi, cikis_tarihi, kisi_sayisi, durum)
WITH RECURSIVE seq AS (
    SELECT 0 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 199
),
odalar AS (
    SELECT oda_id, ROW_NUMBER() OVER (ORDER BY oda_id) - 1 AS idx, COUNT(*) OVER () AS cnt
    FROM Oda
),
misafirler AS (
    SELECT misafir_id, ROW_NUMBER() OVER (ORDER BY misafir_id) - 1 AS idx, COUNT(*) OVER () AS cnt
    FROM Misafir
)
SELECT
    m.misafir_id,
    o.oda_id,
    DATE_ADD('2026-01-05', INTERVAL ((s.n DIV o.cnt) * 4) DAY),
    DATE_ADD(DATE_ADD('2026-01-05', INTERVAL ((s.n DIV o.cnt) * 4) DAY), INTERVAL 2 DAY),
    1 + (s.n MOD 3),
    CASE
        WHEN DATE_ADD('2026-01-05', INTERVAL ((s.n DIV o.cnt) * 4 + 2) DAY) < '2026-12-01' THEN 'tamamlandi'
        WHEN s.n MOD 11 = 0 THEN 'iptal'
        WHEN s.n MOD 5 = 0 THEN 'beklemede'
        ELSE 'onayli'
    END
FROM seq s
JOIN odalar o ON o.idx = (s.n MOD o.cnt)
JOIN misafirler m ON m.idx = (s.n MOD m.cnt);

-- 5) Dogrulama
SELECT
    (SELECT COUNT(*) FROM Oda) AS oda_sayisi,
    (SELECT COUNT(*) FROM Misafir) AS misafir_sayisi,
    (SELECT COUNT(*) FROM Rezervasyon) AS rezervasyon_sayisi;

SET SQL_NOTES = @OLD_SQL_NOTES;
