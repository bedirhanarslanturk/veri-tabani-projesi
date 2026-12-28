# Otel Rezervasyon ve Konaklama Yönetim Sistemi

YZM2033 · Veri Tabanı Yönetim Sistemleri  
Bedirhan Arslantürk ve Abdurrahman Eren Eşkielma

[Proje raporu](docs/proje-raporu.md) · [Tanıtım videosu](https://youtu.be/SOtigXXOrFY) · [Postman koleksiyonu](docs/postman-collection.json) · [ER diyagramı](docs/ER%20Diyagram.drawio.png) · [Canlı SQL kontrolleri](sql/11_canli_kontrol.sql)

Java 17, Spring Boot 3.3.5, MySQL 8 ve tarayıcıda çalışan HTML, CSS ve JavaScript kullanılır. Spring Boot hem paneli hem de REST API'yi sunar.

## Windows'ta çalıştırma

1. MySQL 8 sunucusunun 3306 portunda çalıştığını doğrulayın. Yerel örnek kurulum için yeni şema, tablo, tetikleyici, görünüm ve prosedür oluşturabilen bir hesap gerekir. Varsayılan kullanıcı `root`.
2. Depodan çalıştırıyorsanız JDK 17 veya üstü ve Maven 3.9+ ile [Savunma-Baslat.cmd](Savunma-Baslat.cmd) dosyasını açın. JAR yoksa ilk çalıştırmada Maven bağımlılıkları indirir ve derler. Hazır JAR bulunan pakette Maven gerekmez.
3. **Prova** veya **Savunma** seçin. Yerel MySQL parolasını yalnızca açılan pencereye girin. Uygulama parolayı dosyaya kaydetmez.
4. [Paneli açın](http://localhost:8081/). Konsol açık kalmalıdır. Yönetici bilgileri seçili gelir. **Giriş yap** düğmesine basın.

Prova için `otel_savunma_prova`, sunum için `otel_savunma` kullanılır. İlk açılışta 20 oda, 50 misafir ve 200 rezervasyon oluşturulur. Eski `otel_yonetim` şemasına dokunulmaz. Sonraki açılışlarda veriler korunur. Örnek tarihler ilk kurulumu temel alır. Sunum ortamını sunum günü, savunma başlamadan önce hazırlayın.

Kaynak değiştirildiyse uygulamayı kapatın. `backend` içinde `mvn clean package` çalıştırın. Ön yüz ve SQL dosyaları derlemede JAR'a eklenir. Mevcut şemalara kendiliğinden güncelleme uygulanmaz.

## Yerel örnek hesaplar

| Kullanıcı | Rol | İşlemler |
|---|---|---|
| admin | Yönetici | Resepsiyon işlemleri, ana veriler ve aylık rapor |
| resepsiyon | Resepsiyonist | Rezervasyon, konaklama, hizmet, ödeme ve odalar |
| misafir | Misafir | Oda arama, kendi rezervasyonları, iptal ve geçmiş |

Üç örnek hesabın yerel demo parolası `OtelDemo!26`. Örnek veriler kurgusaldır. Uygulama 127.0.0.1'e bağlıdır. Bu hesaplarla internet yayını yapılmamalıdır.

## Canlı gösterim

1. **Rezervasyonlar** sayfasında 1 numaralı misafir ve 1 numaralı oda için bugünden yarına bir kişilik kayıt girin. Aynı verileri tekrar gönderin. İlk kayıt 201, ikinci kayıt 409 verir.
2. **Çıkış ve ödeme** sayfasında 1 numaralı konaklamayı, yani 201 numaralı odayı seçin. **Eksik ödeme dene** ile işlem öncesi ve sonrası sütunlarını karşılaştırın. Tam tutarla çıkışı yaptığınızda bu örnek konaklama kapanır.
3. **Oda durumu**, **Günün akışı** ve **Konaklamalar** ekranları görünümleri kullanır. **Aylık rapor** prosedür sonucu döndürür. İşlem günlüğü ödeme ve rezervasyon değişikliklerini gösterir.
4. Workbench'te [kontrol sorgularını](sql/11_canli_kontrol.sql) doğru şemada, tek tek çalıştırın. Başarılı çıkışı tekrar göstermek için başka bir açık hesap seçin.

## Elle kurulum ve test

Başlatıcı ilk kurulumu otomatik yapar. Elle kurulum gerekiyorsa **yeni bir ortamda** `sql` altındaki 00, 04, 05, 06, 08, 09 ve 10 dosyalarını sırayla bir kez çalıştırın. 07 ve 11 sorgu dosyalarıdır. `SPRING_DATASOURCE_PASSWORD` değerini yerel ortamda tanımlayıp `backend` dizininde `mvn spring-boot:run` çalıştırın. Parolaları depoya eklemeyin.

Postman testlerini aynı sırayla yalnızca **Prova** verisiyle çalıştırın. Koleksiyon bir rezervasyon oluşturur ve iptal eder. Başarılı ödeme bölümü varsayılan olarak kapalıdır. Detaylar koleksiyon açıklamasındadır. [Ayrı test betiği](tests/prova.mjs) taze, tek kullanımlık bir test veritabanı ve 18081 portunda çalışan uygulama gerektirir. Bu betik konaklama kapatır ve örnek verileri değiştirir.

![Temel varlıklar ve ilişkiler](docs/ER%20Diyagram.drawio.png)
