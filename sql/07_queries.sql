USE otel_savunma2;

-- 1. oda durumu ve tip bilgisi
select
    o.oda_numarasi,
    o.kat,
    ot.tip_adi,
    ot.kapasite,
    o.durum,
    coalesce(sf.gecelik_fiyat, ot.temel_fiyat) as guncel_fiyat
from Oda o
join OdaTipi ot on o.oda_tipi_id = ot.oda_tipi_id
left join SezonFiyati sf
    on sf.oda_tipi_id = ot.oda_tipi_id
    and curdate() between sf.baslangic_tarihi and sf.bitis_tarihi
order by o.oda_numarasi;

-- 2. rezervasyon ve misafir listesi
select
    r.rezervasyon_id,
    concat(m.ad, ' ', m.soyad) as misafir_adi,
    m.telefon,
    o.oda_numarasi,
    r.giris_tarihi,
    r.cikis_tarihi,
    r.kisi_sayisi,
    r.durum
from Rezervasyon r
join Misafir m on r.misafir_id = m.misafir_id
join Oda o on r.oda_id = o.oda_id
order by r.rezervasyon_id;

-- 3. konaklama bazinda toplam ek hizmet tutari
select
    k.konaklama_id,
    concat(m.ad, ' ', m.soyad) as misafir_adi,
    o.oda_numarasi,
    coalesce(sum(kh.adet * eh.birim_fiyat), 0) as ek_hizmet_toplami
from Konaklama k
join Rezervasyon r on k.rezervasyon_id = r.rezervasyon_id
join Misafir m on r.misafir_id = m.misafir_id
join Oda o on r.oda_id = o.oda_id
left join KonaklamaHizmeti kh on k.konaklama_id = kh.konaklama_id
left join EkHizmet eh on kh.ek_hizmet_id = eh.ek_hizmet_id
group by k.konaklama_id, misafir_adi, o.oda_numarasi
order by k.konaklama_id;

-- 4. konaklama bazinda toplam odeme
select
    k.konaklama_id,
    o.oda_numarasi,
    coalesce(sum(od.tutar), 0) as odenen_tutar,
    group_concat(distinct od.odeme_turu order by od.odeme_turu separator ', ') as odeme_turleri
from Konaklama k
join Rezervasyon r on k.rezervasyon_id = r.rezervasyon_id
join Oda o on r.oda_id = o.oda_id
left join Odeme od on k.konaklama_id = od.konaklama_id
group by k.konaklama_id, o.oda_numarasi
order by k.konaklama_id;

-- 5. trigger log kayitlari
select
    log_id,
    tablo_adi,
    islem_turu,
    kayit_id,
    eski_veri,
    yeni_veri,
    islem_zamani
from IslemLog
order by log_id desc;
