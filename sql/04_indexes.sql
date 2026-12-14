use otel_yonetim;
-- sık aranan alanlara indeksler
create index idx_oda_durum on Oda(durum);
create index idx_rez_tarih on Rezervasyon(giris_tarihi, cikis_tarihi);
create index idx_rez_durum on Rezervasyon(durum);
create index idx_misafir_tc on Misafir(tc_pasaport_no);
create index idx_konak_giris on Konaklama(gercek_giris_zamani);
create index idx_log_tablo_tarih on IslemLog(tablo_adi, islem_zamani);
