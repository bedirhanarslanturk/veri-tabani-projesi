# Otel Rezervasyon ve Konaklama Yönetim Sistemi

YZM2033 · Bedirhan Arslantürk ve Abdurrahman Eren Eşkielma  
[Tanıtım videosu · YouTube](https://youtu.be/SOtigXXOrFY) · [Uygulamalı testler · MP4](Avlu-Otel-Demo.mp4) · [Postman](postman-collection.json) · [Kurulum](../README.md)

## 1. Kapsam ve görevler

Sistem misafirin oda aramasından başlayıp rezervasyon, konaklama, ek hizmet ve tahsilata kadar ilerler. Resepsiyon açık hesapları takip eder. Yönetici odaları, oda tiplerini, sezon fiyatlarını, ek hizmetleri ve personeli yönetir.

İlk proje raporundaki iş bölümünde Bedirhan Arslantürk çıkış işlemi, JWT, prosedür bağlantısı ve arayüzü, Abdurrahman Eren Eşkielma örnek veriler, denetleyiciler, Postman ve raporu üstlenmiştir.

## 2. Veri modeli

![Kavramsal ER diyagramı](ER%20Diyagram.drawio.png)

[Düzenlenebilir diyagram](er-diyagrami.drawio) kavramsal ilişkileri gösterir. [Fiziksel şemada](../sql/00_all_tables.sql) 13 iş ve günlük tablosu ile bir yardımcı tablo bulunur. Bir rezervasyona en fazla bir konaklama bağlanır. Bir konaklamada birden çok ödeme olabilir. Konaklama ve ek hizmet arasındaki çoktan çoğa ilişkiyi `KonaklamaHizmeti` tablosu kurar. `TemizlikKaydi` oda ile görevliyi tarihe göre eşleştirir.

| Bağımlılık | Tasarım kararı |
|---|---|
| oda_id → oda_tipi_id → kapasite, temel_fiyat | Kapasite ve temel fiyat OdaTipi'nde tutulur. |
| misafir_id → ad, soyad, eposta | Rezervasyon misafirin anahtarını saklar. İletişim verisi kopyalanmaz. |
| ek_hizmet_id → hizmet_adi, birim_fiyat | Ad ve birim fiyat EkHizmet'te, ziyaret sırasında alınan adet KonaklamaHizmeti'ndedir. |

Alanlar tekil değerler taşır. Birleşik anahtarlı `AktifOdaGecesi(oda_id, gece)` tablosunda kısmi bağımlı bir alan yoktur. Geçişli bağımlılıkların tablolara ayrılması üçüncü normal formun temelidir. İlk yükleme 20 oda, 50 misafir ve 200 rezervasyon içerir.

## 3. Tarih çakışması ve tetikleyiciler

Giriş günü dahildir. Çıkış günü aynı odaya yeni misafir alınabilir. Aralıkların kesişme kuralı `eski.giris < yeni.cikis AND eski.cikis > yeni.giris`. İptal ve tamamlanmış kayıtlar yeni tarihleri tutmaz.

[Rezervasyon tetikleyicileri](../sql/05_triggers.sql) ekleme ve güncellemede `sp_geceleri_ayir` prosedürünü çağırır. Prosedür oda satırını kilitler. Her aktif gece için bir anahtar ekler. İki işlem aynı anahtarı ekleyemez. Tekrarlı anahtar hatası SQLSTATE 45000 ile çakışma mesajına çevrilir. InnoDB o ifadedeki diğer gece değişikliklerini de geri alır. İptal veya silme geceleri serbest bırakır. Kural, doğrudan SQL yazımlarında da geçerlidir.

Konaklama başladığında oda dolu olur. Gerçek çıkış zamanı ilk kez girildiğinde tetikleyici odayı temizliğe ayırır. Rezervasyon ve ödeme tablolarında ekleme, güncelleme ve silme işlemleri IslemLog'a yazılır.

## 4. Çıkış, ödeme ve geri alma

`POST /api/resepsiyon/checkout` → `KonaklamaController` → [CheckoutService](../backend/src/main/java/com/otel/service/CheckoutService.java) → [KonaklamaRepository](../backend/src/main/java/com/otel/repository/KonaklamaRepository.java) → [sp_checkout_islemi](../sql/09_transaction_checkout.sql). JDBC parametreleri konaklama ID, tutar ve ödeme türüdür. Sunucu çıkış anını CURRENT_TIMESTAMP ile belirler.

Prosedür START TRANSACTION ile başlar ve konaklamayı FOR UPDATE ile kilitler. Çıkış zamanı, tetiklenen oda durumu ve rezervasyon durumu değişir. Tutar doğrulaması bu yazımlardan sonra yapılır. Hata durumunda EXIT HANDLER, ROLLBACK ve RESIGNAL çalıştırır. Başarılı tahsilat ödeme satırıyla birlikte COMMIT edilir. İşlemin tek sahibi MySQL prosedürüdür.

| Konaklama 1 · Oda 201 | Başlangıç | 5.649 TL denemesi | 5.650 TL tahsilat |
|---|---|---|---|
| Rezervasyon | onayli | onayli | tamamlandi |
| Oda | dolu | dolu | temizlikte |
| Çıkış zamanı | NULL | NULL | Dolu |
| Ödeme sayısı | 0 | 0 | 1 |
| İlgili günlük kaydı | 1 | 1 | 3 |
| Kalan borç | 5.650 TL | 5.650 TL | 0 TL |

İlk kurulum günündeki örnekte ilk gece 1.850 TL, sezon kapsamındaki ikinci gece 2.400 TL'dir. İki kahvaltı ve bir spa hizmeti 1.400 TL tutar. Ön ödeme varsa toplamdan düşülür. Yinelenen çıkış isteği ikinci tahsilat oluşturmaz.

## 5. API ve yetkilendirme

Girişte BCrypt doğrulaması yapılır. Sunucu rolü Kullanici tablosundan alır ve JWT'ye yazar. İstekler `Authorization: Bearer <token>` başlığıyla gelir. Filtre imzayı ve süreyi doğrular. Eksik oturuma 401, yetersiz role 403 döner. Misafir ID'si oturumdan alınır. Denetleyiciler HTTP isteklerini servislere iletir. Servisler yetki, kimlik ve veri kurallarını uygular. JDBC sorguları repository sınıflarındadır. Örneğin `YeniRezervasyon` kayıt modeli `RezervasyonController` üzerinden `RezervasyonService` katmanına ulaşır. Misafir kimliği oturumdan çözülür ve `RezervasyonRepository.ekle` parametreli INSERT çalıştırır. Konaklama, çıkış ve rapor işlemleri de aynı katman ayrımını izler.

| İstek | MySQL nesnesi |
|---|---|
| GET /api/musait-odalar | sp_musait_odalari_getir |
| GET /api/resepsiyon/hesap/{id} | sp_konaklama_toplam_tutar |
| GET /api/resepsiyon/bugun | v_bugun_giris_cikis |
| GET /api/resepsiyon/aktif | v_aktif_konaklama_ozeti |
| GET /api/resepsiyon/odalar | v_oda_durumu |
| GET /api/admin/rapor | sp_aylik_rapor |

[Aylık rapor](../sql/08_procedures_views.sql) ay sınırlarını aşan konaklamaların ilgili ay içindeki gecelerini sayar. Doluluk, onaylı ve tamamlanmış oda-gecelerin tüm odaların ay içindeki takvim kapasitesine oranıdır. Gelir aynı ayda yapılan ödemelerin toplamıdır.

## 6. İndeks deneyi

Oda numarası ve misafir e-postası UNIQUE dizinleriyle korunur. [Birleşik indeks](../sql/04_indexes.sql) oda ve durum eşitliklerinden sonra giriş tarihine göre aralığı daraltır. Çıkış tarihi ek filtre olarak kullanılır.

MySQL 8.0.46 üzerinde 200 rezervasyonla [aynı COUNT sorgusu](../sql/11_canli_kontrol.sql) iki farklı planla çalıştırıldı. 14 numaralı oda kimliği ve 30 günlük tarih aralığı seçildi. EXPLAIN ANALYZE çıktısında kök düğümün bitiş süresi kaydedildi.

| Plan | Okunan satır | Sonuç sayısı | Ölçülen süre |
|---|---:|---:|---:|
| IGNORE INDEX ile tablo taraması | 200 | 4 | 0,0982 ms |
| FORCE INDEX ile kapsayan aralık taraması | 4 | 4 | 0,0272 ms |

Bu tek çalıştırmada taranan satır sayısı 200'den 4'e düştü. Süreler veri dağılımı, önbellek ve donanıma göre değişebilir. Ölçümde indeks silinmedi.

## 7. Doğrulama ve sınırlar

Ayrı MySQL örneğinde aynı oda ve tarihlere beş eşzamanlı istek gönderildi. Bir istek 201, dört istek 409 döndürdü. İptalden sonra oda yeniden bulundu. Ardışık tarihler kabul edildi. Giriş, ek hizmet, yeni hesap, yönetim işlemleri ve aylık rapor da denendi. Postman koleksiyonu Newman ile varsayılan akışta 33/33, ödeme ve yazma senaryoları açıkken 73/73 doğrulamadan geçti. Bu sayılar iki ayrı çalıştırmaya aittir. Beş yönetim kaynağının ekleme, düzenleme ve silme işlemleri, misafir kaydı, giriş ve hizmet ekleme de ikinci çalıştırmada sınandı. Tarayıcıda üç role ait ekranlar, rezervasyon çakışması ve ödeme öncesi ile sonrası kontrol edildi.

Bu sürüm yerel eğitim ortamı içindir. Ödeme yalnızca örnek veritabanına kaydedilir. Gerçek kart işlemi veya e-posta gönderimi yapılmaz. Hesapta gerçek giriş tarihiyle açık hesap için bugünün tarihi, kapanmış hesap için gerçek çıkış tarihi kullanılır. Aynı gün çıkış bir gecedir. Her gecede o tarihte geçerli son başlayan sezon tarifesi, yoksa oda tipinin temel fiyatı kullanılır. Hizmetler eklenir, ön ödemeler düşülür. Hesap güncel tarifelerden yeniden üretilir. Bu nedenle sonradan fiyat değiştirildiğinde geçmiş hesap dökümü etkilenebilir. Ödeme kayıtlarındaki tahsilat tutarları korunur. Tek rezervasyon ve hesap için üst sınır 365 gecedir.

### Ek kontrol sonuçları

| Senaryo | Gözlenen sonuç |
|---|---|
| İki eşzamanlı çıkış | Tek ödeme, bir HTTP 200 ve bir HTTP 409 |
| Erken çıkış, oda 301 | 2.900 TL oda + 750 TL hizmet − 1.000 TL ön ödeme = 2.650 TL |
| Giriş günü çıkış, oda 102 | Bir gece ve kahvaltı için 1.450 TL |
| Bir gün geç çıkış, oda 103 | Ayrı test şemasında prosedüre ertesi gün verildi. Oda bedeli 1.200 TL’den 2.400 TL’ye çıktı. |
| Hatalı ödeme türü | ROLLBACK sonrası açık hesap değişmedi. |

[Ek videoda](Avlu-Otel-Demo.mp4) aynı rezervasyonu iki kez kaydetme, eksik tutarla çıkış denemesi, başarılı ödeme, işlem günlüğü ve oda görünümü sırasıyla gösterilir.
