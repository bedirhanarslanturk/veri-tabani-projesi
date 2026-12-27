# Otel Rezervasyon ve Konaklama Yönetim Sistemi — Proje Raporu

## 1. Proje Özeti
Bu proje, MySQL veritabanı, Java Spring Boot backend ve HTML/CSS/JS frontend kullanılarak geliştirilmiş, 3NF uyumlu bir otel rezervasyon ve konaklama yönetim sistemidir.

## 2. Grup Üyeleri ve Görev Dağılımı
* **Bedirhan Arslantürk (`bedirhanarslanturk`):** Check-out transaction/rollback SQL betiği, JWT ve rol bazlı güvenlik altyapısı (`JwtService`, `SecurityConfig`), stored procedure çağrısı ve `CheckoutService`, frontend temel ekranları ve API entegrasyonu (`frontend/`).
* **Abdurrahman Eren Eşkielma (`ereneskielma`):** Büyük seed veri seti (`sql/10_seed_large.sql`), `AuthController` ve oda çakışma kontrollü `RezervasyonController`, Postman koleksiyonu (`docs/postman-collection.json`), proje raporu.

## 3. Veritabanı Mimarisi (MySQL, 3NF)
* `sql/09_transaction_checkout.sql`: Check-out sırasında `TRANSACTION` ve `ROLLBACK` mantığı.
* `sql/10_seed_large.sql`: 20 oda, 50 misafir ve 200 rezervasyon içeren test veri seti.
* `sp_checkout_rezervasyon`: Rezervasyon çıkış işlemlerini atomik olarak yürüten stored procedure.

## 4. Backend (Java Spring Boot)
* `POST /api/auth/login`: Kullanıcı adı ve rol bilgisiyle JWT üretir.
* `GET /api/resepsiyon/rezervasyonlar`: Mevcut rezervasyonları listeler.
* `POST /api/resepsiyon/rezervasyonlar`: Oda/tarih çakışma kontrolü yaparak yeni rezervasyon oluşturur (çakışmada `409 Conflict` döner).
* `CheckoutService`: `sp_checkout_rezervasyon` stored procedure'ünü `@Transactional` olarak çağırır.

## 5. Frontend ve API Testleri
* **Frontend:** `frontend/index.html`, `styles.css`, `app.js` dosyaları üzerinden JWT girişi, rezervasyon listeleme ve yeni rezervasyon ekleme (çakışma uyarılı) yapılır.
* **Test:** `docs/postman-collection.json` ile tüm temel uç noktalar test edilir.

## 6. Canlı Savunma Bilgisi
* **Tarih / Saat:** 29 Aralık 2026, 09:30
* **Akış:** Veritabanı şeması ve 3NF -> Çakışma kontrolü ve check-out akışı -> Postman / frontend canlı gösterimi.
