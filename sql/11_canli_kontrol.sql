-- Workbench'te bu dosyadaki sorgular salt okunurdur.
-- Savunma için aşağıdaki satırı, Prova için USE otel_savunma_prova2; çalıştırın.
USE otel_savunma2;

SELECT DATABASE() AS secili_sema, (SELECT COUNT(*) FROM Oda) AS oda,
       (SELECT COUNT(*) FROM Misafir) AS misafir,
       (SELECT COUNT(*) FROM Rezervasyon) AS rezervasyon;

SELECT * FROM v_bugun_giris_cikis;
SELECT * FROM v_oda_durumu ORDER BY oda_numarasi;
SELECT * FROM v_aktif_konaklama_ozeti;
CALL sp_musait_odalari_getir(CURDATE(), CURDATE() + INTERVAL 1 DAY, 1);
CALL sp_aylik_rapor(YEAR(CURDATE()),MONTH(CURDATE()));

-- Bu iki sorguyu önce, eksik ödemeden sonra ve tam ödemeden sonra tekrarlayın.
CALL sp_konaklama_toplam_tutar(1);
SELECT k.konaklama_id, k.gercek_cikis_zamani, r.durum AS rezervasyon, o.oda_numarasi, o.durum AS oda,
       (SELECT COUNT(*) FROM Odeme WHERE konaklama_id=k.konaklama_id) AS odeme_sayisi
FROM Konaklama k JOIN Rezervasyon r ON r.rezervasyon_id=k.rezervasyon_id
JOIN Oda o ON o.oda_id=r.oda_id WHERE k.konaklama_id=1;

SELECT * FROM IslemLog ORDER BY log_id DESC LIMIT 8;
SHOW CREATE TRIGGER trg_rez_before_insert;
SHOW CREATE TRIGGER trg_konak_after_update;
SHOW CREATE PROCEDURE sp_checkout_islemi;
SHOW INDEX FROM Rezervasyon;

-- Aynı sorgu için iki farklı yürütme planı. İndeks silinmez.
EXPLAIN ANALYZE SELECT COUNT(*) FROM Rezervasyon
IGNORE INDEX (idx_rez_oda_durum_tarih,idx_rez_durum,idx_rez_tarih)
WHERE oda_id=14 AND durum='onayli'
  AND giris_tarihi<CURDATE()+INTERVAL 30 DAY AND cikis_tarihi>CURDATE();

EXPLAIN ANALYZE SELECT COUNT(*) FROM Rezervasyon
FORCE INDEX (idx_rez_oda_durum_tarih)
WHERE oda_id=14 AND durum='onayli'
  AND giris_tarihi<CURDATE()+INTERVAL 30 DAY AND cikis_tarihi>CURDATE();
