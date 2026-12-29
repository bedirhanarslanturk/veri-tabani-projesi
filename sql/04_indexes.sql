USE otel_savunma2;
-- sık aranan alanlara indeksler
create index idx_oda_durum on Oda(durum);
create index idx_rez_tarih on Rezervasyon(giris_tarihi, cikis_tarihi);
create index idx_rez_durum on Rezervasyon(durum);
create index idx_rez_oda_durum_tarih on Rezervasyon(oda_id, durum, giris_tarihi, cikis_tarihi);
create index idx_sezon_tarih on SezonFiyati(oda_tipi_id, baslangic_tarihi, bitis_tarihi);
create index idx_temizlik_tarih on TemizlikKaydi(oda_id, tarih, temizlik_id);
create index idx_odeme_tarih on Odeme(tarih);
create index idx_konak_giris on Konaklama(gercek_giris_zamani);
create index idx_log_tablo_tarih on IslemLog(tablo_adi, islem_zamani);
