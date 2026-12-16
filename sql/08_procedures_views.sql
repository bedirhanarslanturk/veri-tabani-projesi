use otel_yonetim;

-- aktif konaklamalarin ozet gorunumu
create or replace view v_aktif_konaklama_ozeti as
select
    k.konaklama_id,
    r.rezervasyon_id,
    concat(m.ad, ' ', m.soyad) as misafir_adi,
    o.oda_numarasi,
    ot.tip_adi as oda_tipi,
    k.gercek_giris_zamani,
    k.gercek_cikis_zamani,
    concat(p.ad, ' ', p.soyad) as islemi_acan_personel
from Konaklama k
join Rezervasyon r on k.rezervasyon_id = r.rezervasyon_id
join Misafir m on r.misafir_id = m.misafir_id
join Oda o on r.oda_id = o.oda_id
join OdaTipi ot on o.oda_tipi_id = ot.oda_tipi_id
join Personel p on k.personel_id = p.personel_id;

delimiter //

-- verilen tarih araliginda musait odalari donduren prosedur
create procedure sp_musait_odalari_getir(
    in p_giris date,
    in p_cikis date
)
begin
    select
        o.oda_id,
        o.oda_numarasi,
        o.kat,
        ot.tip_adi,
        ot.kapasite,
        coalesce(sf.gecelik_fiyat, ot.temel_fiyat) as gecelik_fiyat
    from Oda o
    join OdaTipi ot on o.oda_tipi_id = ot.oda_tipi_id
    left join SezonFiyati sf
        on sf.oda_tipi_id = ot.oda_tipi_id
        and p_giris between sf.baslangic_tarihi and sf.bitis_tarihi
    where o.durum <> 'bakimda'
      and o.oda_id not in (
          select r.oda_id
          from Rezervasyon r
          where r.durum in ('beklemede', 'onayli')
            and p_giris < r.cikis_tarihi
            and p_cikis > r.giris_tarihi
      )
    order by o.oda_numarasi;
end //

-- konaklama basina toplam ucreti hesaplayan prosedur
create procedure sp_konaklama_toplam_tutar(
    in p_konaklama_id int
)
begin
    declare v_gece_sayisi int default 1;
    declare v_oda_ucreti decimal(10,2) default 0.00;
    declare v_hizmet_ucreti decimal(10,2) default 0.00;

    select
        greatest(1, datediff(r.cikis_tarihi, r.giris_tarihi)),
        coalesce(sf.gecelik_fiyat, ot.temel_fiyat)
    into v_gece_sayisi, v_oda_ucreti
    from Konaklama k
    join Rezervasyon r on k.rezervasyon_id = r.rezervasyon_id
    join Oda o on r.oda_id = o.oda_id
    join OdaTipi ot on o.oda_tipi_id = ot.oda_tipi_id
    left join SezonFiyati sf
        on sf.oda_tipi_id = ot.oda_tipi_id
        and r.giris_tarihi between sf.baslangic_tarihi and sf.bitis_tarihi
    where k.konaklama_id = p_konaklama_id;

    select coalesce(sum(kh.adet * eh.birim_fiyat), 0.00)
    into v_hizmet_ucreti
    from KonaklamaHizmeti kh
    join EkHizmet eh on kh.ek_hizmet_id = eh.ek_hizmet_id
    where kh.konaklama_id = p_konaklama_id;

    select
        p_konaklama_id as konaklama_id,
        v_gece_sayisi as gece_sayisi,
        (v_gece_sayisi * v_oda_ucreti) as oda_toplam,
        v_hizmet_ucreti as ek_hizmet_toplam,
        (v_gece_sayisi * v_oda_ucreti) + v_hizmet_ucreti as genel_toplam;
end //

delimiter ;
