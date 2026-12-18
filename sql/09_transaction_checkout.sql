use otel_yonetim;

delimiter //

drop procedure if exists sp_checkout_islemi //

create procedure sp_checkout_islemi(
    in p_konaklama_id int,
    in p_odeme_tutar decimal(10,2),
    in p_odeme_turu varchar(30),
    in p_cikis_zamani datetime
)
begin
    declare v_oda_id int;
    declare v_mevcut_cikis datetime;

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    select r.oda_id, k.gercek_cikis_zamani
    into v_oda_id, v_mevcut_cikis
    from Konaklama k
    join Rezervasyon r on k.rezervasyon_id = r.rezervasyon_id
    where k.konaklama_id = p_konaklama_id
    for update;

    if v_oda_id is null then
        signal sqlstate '45000' set message_text = 'Konaklama kaydi bulunamadi';
    end if;

    if v_mevcut_cikis is not null then
        signal sqlstate '45000' set message_text = 'Bu konaklama icin cikis zaten yapilmis';
    end if;

    if p_odeme_tutar is null or p_odeme_tutar <= 0 then
        signal sqlstate '45000' set message_text = 'Gecersiz odeme tutari';
    end if;

    insert into Odeme (konaklama_id, tutar, odeme_turu)
    values (p_konaklama_id, p_odeme_tutar, p_odeme_turu);

    update Konaklama
    set gercek_cikis_zamani = p_cikis_zamani
    where konaklama_id = p_konaklama_id;

    commit;
end //

delimiter ;
