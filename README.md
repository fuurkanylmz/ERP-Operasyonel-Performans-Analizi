# Uçtan Uca ERP Operasyonel Performans ve MRP Analitiği

Endüstriyel makine üretimi yapan bir işletmenin (**Hidrolik Pres HP-200**, **Konveyör Tahrik Modülü KM-50** ve **Otomasyon Panosu KP-10**) temel ERP süreçlerini uçtan uca modelleyen **MS SQL Server**, **Power BI** ve **Excel MRP** portföy projesidir.

Proje, dış tedarikçilerden bileşen alımından üretim hattı tüketimine, müşteri sevkiyatından 4 haftalık malzeme ihtiyaç planlamasına kadar altı temel ERP modülünü tek mimaride birleştirir: **MM (Satınalma), QM (Kalite), PP (Üretim), SD (Satış), EWM (Depo & Sevkiyat) ve MRP (Malzeme İhtiyaç Planlaması).**

> **Hızlı İnceleme (Kurulum Gerektirmez):** Bilgisayarında Power BI Desktop veya SQL Server kurulu olmayan değerlendiriciler; raporun tamamını [**ERP_Operasyon_Analizi.pdf**](./ERP_Operasyon_Analizi.pdf) dosyasından, tüm iş kurallarını ve KPI tanımlarını [**05_ERP_Fonksiyonel_Analiz_BRD.md**](./05_ERP_Fonksiyonel_Analiz_BRD.md) dokümanından, etkileşimli planlama motorunu ise [**06_MRP_Net_Ihtiyac_Modeli.xlsx**](./06_MRP_Net_Ihtiyac_Modeli.xlsx) dosyasından doğrudan inceleyebilir.

---

## Proje Kapsamı ve Süreç Mimarisi

1. **Tedarikten Ödemeye (P2P / MM–QM):** Tedarikçi bazlı teslimat gecikmelerinin ve mal kabul aşamasındaki kalite red oranlarının takibi (*Aksaray Ana Hammadde Deposu*).
2. **Üretimden Stoğa (M2S / PP):** İş emirlerine bağlı üretim sarfiyatı ve fire analizleri (*Konya Üretim ve Montaj Deposu*).
3. **Siparişten Tahsilata (O2C / SD–EWM):** Müşteri siparişlerinin depo toplama (picking) süreleri, eksik teslimatlar ve **OTIF (On-Time In-Full)** performansının ölçümü (*Aksaray Mamul ve Sevkiyat* ile *Ankara Yedek Parça ve Sarf* depoları).
4. **Malzeme İhtiyaç Planlaması (MRP):** Ürün ağacı (BOM), 4 haftalık Ana Üretim Planı (MPS), emniyet stoğu, sipariş katı (**MOQ**) ve 1–2 haftalık tedarik sürelerine (lead time) göre haftalık zaman fazlı satınalma sipariş planlaması.

---

## Rapor ve Model Ekran Görüntüleri

### 1. Satınalma, Kalite ve Üretim Analizi (MM–QM–PP)
Tedarikçi teslimat gecikmeleri, kalite red kırılımları ve üretim hattı tüketim/fire takibi:

![Tedarik ve Üretim Dashboard](./dashboard_v1_tedarik_uretim.png)

### 2. Satış, Depo ve Sevkiyat Performansı (SD–EWM)
Gerçekleşen ciro, OTIF oranı, ortalama depo toplama süresi, müşteri segmenti kırılımları ve yalnızca fiili sevkiyat yapan depolarla sınırlandırılmış operasyon takibi:

![Satış ve Sevkiyat Dashboard](./dashboard_v2_satis_sevkiyat.png)

### 3. Dinamik Zaman Fazlı MRP Modeli (Excel)
`BOM` → `MPS` → `Net İhtiyaç` akışıyla çalışan, `B9` açılır listesi üzerinden seçilen bileşene göre haftalık kapanış stoğunu ve sipariş açılış haftasını anlık hesaplayan planlama ekranı:

![MRP Net İhtiyaç Modeli](./mrp_net_ihtiyac_modeli.png)

**4 Haftalık MRP Öne Çıkan Bulgular:**
* **Toplam Planlanan Satınalma Bütçesi:** **₺1.947.500** (`MZ-1005`, `MZ-1006`, `MZ-1007` için `SATINALMA AÇ`; mevcut ve yoldaki stoğu yeterli olan `MZ-1008` için `STOK YETERLİ`).
* **Bütçe Yoğunluğu:** Planlanan bütçenin %60'ı (`₺1.170.000`) yüksek birim maliyetli `MZ-1007` PLC Kontrol Kartı tedarikinden oluşmaktadır.
* **Kritik Zamanlama Uyarısı:** 2 haftalık tedarik süresine sahip `MZ-1006` (Hidrolik Kontrol Valfi 24V) için 2. haftadaki üretim açığını kapatmak adına **Hafta 0 (Bugün)** itibarıyla 75 adetlik acil satınalma siparişi açılması gerekmektedir.

---

## Kullanılan Teknolojiler ve Yöntemler

* **MS SQL Server (T-SQL):** İlişkisel tablo tasarımı, referans bütünlüğü (açık siparişler için `NULL DepoID` iş kuralı), keşif sorguları ve raporlama katmanı görünümleri (`Views`).
* **Power BI & DAX:** Tek yönlü (`1:*`) **Yıldız Şema (Star Schema)** veri modeli, OTIF / gecikme / toplama süresi ölçümleri ve koşullu biçimlendirilmiş sipariş tabloları.
* **Microsoft Excel:** Dinamik `BOM` patlatma, `YUKARIYUVARLA` ile MOQ hesaplaması, tedarik süresine bağlı zaman kaydırmalı (lead-time offset) sipariş planı ve veri doğrulama destekli etkileşimli arayüz.
* **Fonksiyonel Analiz:** İş kuralları, depo yetki sınırları ve KPI tanımlarını içeren yapılandırılmış BRD dokümantasyonu.

---

## Klasör ve Dosya Yapısı

| Dosya Adı | Açıklama |
|---|---|
| [`01_Kesif_Sorgulari.sql`](./01_Kesif_Sorgulari.sql) | V1 veri keşfi, tedarikçi ve üretim performans sorguları |
| [`02_Raporlama_Views.sql`](./02_Raporlama_Views.sql) | Power BI V1 katmanı için MM–QM–PP raporlama görünümleri |
| [`03_V2_SD_EWM_Kurulum.sql`](./03_V2_SD_EWM_Kurulum.sql) | V2 satış, depo ve sevkiyat (SD–EWM) tablo kurulumu ve senaryo verileri |
| [`04_V2_SD_EWM_Views.sql`](./04_V2_SD_EWM_Views.sql) | OTIF, depo toplama süresi ve eksik teslimat görünümleri |
| [`05_ERP_Fonksiyonel_Analiz_BRD.md`](./05_ERP_Fonksiyonel_Analiz_BRD.md) | Uçtan uca iş kuralları, yıldız şema, KPI ve MRP fonksiyonel dokümanı |
| [`06_MRP_Net_Ihtiyac_Modeli.xlsx`](./06_MRP_Net_Ihtiyac_Modeli.xlsx) | 3 sekmeli dinamik BOM, MPS ve Zaman Fazlı MRP Excel modeli |
| [`ERP_Operasyon_Analizi.pbix`](./ERP_Operasyon_Analizi.pbix) | 2 sayfalık Power BI kaynak raporu |
| [`ERP_Operasyon_Analizi.pdf`](./ERP_Operasyon_Analizi.pdf) | Power BI raporunun paylaşılabilir PDF çıktısı |
| `dashboard_v1_tedarik_uretim.png` | Sayfa 1 (MM–QM–PP) ekran görüntüsü |
| `dashboard_v2_satis_sevkiyat.png` | Sayfa 2 (SD–EWM) ekran görüntüsü |
| `mrp_net_ihtiyac_modeli.png` | Excel dinamik MRP ekran görüntüsü |

---

## Sürüm Geçmişi (Changelog)

* **V2.0 (Güncel):** SD–EWM (Satış, Depo & Sevkiyat) SQL kurulumu ve OTIF görünümleri, Power BI Sayfa 2, 3 sekmeli dinamik Excel Zaman Fazlı MRP modeli (`BOM` → `MPS` → `Net İhtiyaç`) ve uçtan uca Fonksiyonel Analiz Dokümanı (BRD) eklendi.
* **V1.0 (İlk Sürüm):** MM–QM–PP (Satınalma, Kalite & Üretim) veri modeli, SQL keşif/raporlama görünümleri ve Power BI Sayfa 1 oluşturuldu.
