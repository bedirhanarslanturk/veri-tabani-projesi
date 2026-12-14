use otel_yonetim;

delimiter //

-- yeni rezervasyon girilince loga yaz
create trigger trg_rez_after_insert
after insert on Rezervasyon
for each row
begin
    insert into IslemLog (tablo_adi, islem_turu, kayit_id, eski_veri, yeni_veri)
    values (
        'Rezervasyon',
        'INSERT',
        NEW.rezervasyon_id,
        null,
        concat('oda_id=', NEW.oda_id, ', durum=', NEW.durum, ', giris=', NEW.giris_tarihi)
    );
end //

-- rezervasyon onaylaninca odayi dolu yap
create trigger trg_rez_after_update
after update on Rezervasyon
for each row
begin
    if OLD.durum <> NEW.durum and NEW.durum = 'onayli' then
        update Oda
        set durum = 'dolu'
        where oda_id = NEW.oda_id;
    end if;

    insert into IslemLog (tablo_adi, islem_turu, kayit_id, eski_veri, yeni_veri)
    values (
        'Rezervasyon',
        'UPDATE',
        NEW.rezervasyon_id,
        concat('durum=', OLD.durum),
        concat('durum=', NEW.durum)
    );
end //

-- konaklama cikisi girilince odayi temizlige alma
create trigger trg_konak_after_update
after update on Konaklama
for each row
begin
    declare v_oda_id int;

    if OLD.gercek_cikis_zamani is null and NEW.gercek_cikis_zamani is not null then
        select oda_id into v_oda_id
        from Rezervasyon
        where rezervasyon_id = NEW.rezervasyon_id;

        update Oda
        set durum = 'temizlikte'
        where oda_id = v_oda_id;
    end if;
end //

delimiter ;
