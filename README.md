# ERP Operasyonel Performans ve Tedarik Zinciri Analizi (MM, QM & PP)

Bu proje; bir üretim işletmesinin **Satınalma (MM)**, **Kalite Kontrol (QM)** ve **Üretim Sarfiyat/Fire (PP)** süreçlerini uçtan uca izleyebilmesi için **MS SQL Server** ve **Power BI** kullanılarak geliştirilmiş kurumsal bir karar destek ve operasyonel analiz çalışmasıdır.

![ERP Operasyonel Performans Dashboard](dashboard_onizleme.png)

## 🎯 İş Problemi ve Amaç
Üretim işletmelerinde tedarikçi termin gecikmeleri, mal kabul kalite red oranları ve üretim hattındaki hammadde fireleri çoğu zaman birbirinden kopuk tablolarda takip edilir. Bu çalışmada amaç; satınalmadan üretime uzanan veri akışını tek bir ilişkisel modelde birleştirerek darboğaz yaratan tedarikçileri, depo bazlı stok verimliliğini ve maliyet kaybı yaratan üretim sapmalarını yönetici düzeyinde görünür kılmaktır.

## 🏗️ Veri Mimarisi ve Teknik Altyapı
* **Veritabanı Katmanı (MS SQL Server / T-SQL):** Ham operasyonel veriler üzerinde keşif sorguları (`01_Kesif_Sorgulari.sql`) çalıştırılmış, ardından raporlama performansını optimize etmek için iş kurallarını barındıran SQL View katmanı (`02_Raporlama_Views.sql`) oluşturulmuştur.
* **Veri Modelleme (Star Schema):** Power BI içerisinde Fact tabloları (`vw_Satinalma_MalKabul`, `vw_Uretim_Tuketim`) ile ortak boyut tabloları (`Dim_Tedarikciler`, `Dim_Depolar`) arasında aktif `1 -> *` ilişkilerle **Yıldız Şema (Star Schema)** mimarisi kurulmuştur.
* **DAX ve Metrik Yönetimi:** Tüm KPI hesaplamaları merkezi `_Olculer` tablosu altında toplanarak dinamik filtreleme ve ölçeklenebilir bir rapor yapısı sağlanmıştır.
* **ERP Süreç Mantığı:** Farklı tedarikçilerden alınan hammaddeler mal kabul sonrası depoda ortak stok havuzuna girdiği için, üretim tüketimi ve fire metrikleri tedarikçi yerine **Depo (`DepoID`)** kırılımında filtrelenecek şekilde kurgulanmıştır.

## 📊 Öne Çıkan Analiz Bulguları
* **Tedarikçi Termin Performansı:** Tedarikçi bazlı teslimat analizinde **Ostim Hidrolik** firmasının ortalama **7,8 günlük** gecikme ile üretim planlaması açısından en kritik tedarik riskini oluşturduğu tespit edilmiştir.
* **Mal Kabul Kalite Kontrol (QM):** Genel kalite red oranı **%0,86** seviyesinde seyrederken, **Kızılırmak Ambalaj** tedarikçisinde red oranının **%4,44** seviyesine çıkarak kalite eşiğini aştığı belirlenmiştir.
* **Üretim Fire Analizi (PP):** Toplam üretim tüketiminde **%5,18** seviyesinde gerçekleşen fire oranının tüm depolarda benzer bantta (~%5,1) dağılması, kaybın depo saklama koşullarından ziyade üretim hattı veya ürün reçetesi (BOM) kaynaklı olduğunu ortaya koymuştur.

## 📁 Depo İçeriği
* `01_Kesif_Sorgulari.sql` — Veri doğrulama, veri tipi kontrolleri ve temel keşif sorguları.
* `02_Raporlama_Views.sql` — Power BI veri modelini besleyen işlenmiş SQL View tanımları.
* `ERP_Operasyon_Analizi.pbix` — Star Schema veri modelini ve DAX ölçülerini içeren etkileşimli Power BI dosyası.
* `ERP_Operasyon_Analizi.pdf` — Raporun dışa aktarılmış yönetici özeti PDF çıktısı.
* `dashboard_onizleme.png` — Dashboard ana ekran önizlemesi.

## 🚀 Yol Haritası (Faz 2)
* Mevcut veri modeline **Satış ve Dağıtım (SD)** ile **Gelişmiş Depo Yönetimi (EWM)** tablolarının entegre edilerek müşteri siparişleri, depo toplama (*picking*) süreleri ve **OTIF (On-Time In-Full)** performansının ikinci sayfada modellenmesi.
