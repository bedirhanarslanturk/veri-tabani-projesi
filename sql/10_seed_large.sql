USE otel_savunma;

-- İlk kurulumda 8 misafir ve 8 rezervasyona 42 misafir ve 192 rezervasyon ekler.
-- Kimlikler sabittir. Çakışan kayıt silinmez, kurulum hata verir.

START TRANSACTION;

INSERT INTO Misafir(misafir_id,ad,soyad,tc_pasaport_no,telefon,eposta,dogum_tarihi)
WITH RECURSIVE sayilar(n) AS (
    SELECT 9 UNION ALL SELECT n + 1 FROM sayilar WHERE n < 50
)
SELECT n, CONCAT('Misafir ',n), CONCAT('Örnek ',n),
       CONCAT('DEMO',LPAD(n,4,'0')),LPAD(n,11,'0'),CONCAT('misafir',n,'@example.test'),
       DATE_SUB('2000-01-01',INTERVAL (n * 137) DAY)
FROM sayilar;

-- 7-20 numaralı oda kimliklerine dört günde bir iki gecelik rezervasyon düşer.
-- Geçmiş örnekler en az 8 gün önce biter. Yeni örnekler en erken 5 gün sonra başlar.
INSERT INTO Rezervasyon(rezervasyon_id,misafir_id,oda_id,giris_tarihi,cikis_tarihi,kisi_sayisi,durum,olusturma_tarihi)
WITH RECURSIVE sayilar(n) AS (
    SELECT 0 UNION ALL SELECT n + 1 FROM sayilar WHERE n < 191
), plan AS (
    SELECT n, 7 + MOD(n,14) AS oda,
           CASE WHEN n < 126 THEN DATE_SUB(CURDATE(), INTERVAL (10 + 4 * (n DIV 14)) DAY)
                ELSE DATE_ADD(CURDATE(), INTERVAL (5 + 4 * ((n-126) DIV 14)) DAY) END AS giris
    FROM sayilar
)
SELECT 9 + n, 9 + MOD(n,42), oda, giris, giris + INTERVAL 2 DAY,
       CASE WHEN oda <= 9 THEN 1 WHEN oda BETWEEN 13 AND 16 THEN 3 ELSE 2 END,
       CASE WHEN MOD(n,11)=0 THEN 'iptal' WHEN n < 126 THEN 'tamamlandi'
            WHEN MOD(n,5)=0 THEN 'beklemede' ELSE 'onayli' END,
       CASE WHEN n < 126 THEN giris - INTERVAL 7 DAY ELSE CURDATE() END
FROM plan ORDER BY n;

COMMIT;
