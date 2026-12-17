# Otel Rezervasyon ve Konaklama Yönetim Sistemi

**Proje Üyeleri:** Bedirhan Arslantürk, Abdurrahman Eren Eşkielma  
**Teknolojiler:** MySQL, Java (Spring Boot)

## Proje Özeti
Bu proje; otel odalarının, sezonluk fiyatların, misafir ve personel kayıtlarının, rezervasyon/konaklama süreçlerinin, ek hizmetlerin, ödemelerin ve temizlik takibinin yönetildiği 3NF uyumlu (13 tablolu) ilişkisel bir veritabanı sistemidir.

## ER Diyagramı
![ER Diyagramı](docs/Başlıksız%20Diyagram.drawio.png)

## Veritabanı Kurulum Sırası
MySQL Workbench üzerinden `sql/` klasöründeki dosyalar aşağıdaki sırayla çalıştırılmalıdır:

1. `sql/00_all_tables.sql` — 13 tablonun ve ilişkilerin (FK/PK) oluşturulması
2. `sql/04_indexes.sql` — Performans için indekslerin eklenmesi
3. `sql/05_triggers.sql` — Oda durumu güncelleme ve `IslemLog` trigger'ları
4. `sql/06_seed_data.sql` — Test amaçlı örnek verilerin eklenmesi
5. `sql/07_queries.sql` — Raporlama, JOIN ve log kontrol sorguları
6. `sql/08_procedures_views.sql` — Özet view ve stored procedure tanımları
