# Fonksiyonel Süreç Analizi ve İş Gereksinimleri Dokümanı (BRD)

**Proje:** Uçtan Uca ERP Operasyonel Performans ve MRP Analitiği  
**Kapsam Modülleri:** MM (Satınalma), QM (Kalite), PP (Üretim), SD (Satış), EWM (Depo & Sevkiyat), MRP (Malzeme İhtiyaç Planlaması)  
**Hazırlayan:** Furkan (YBS / Fonksiyonel ERP Danışman Adayı)  
**Sürüm:** 2.0 (Final)  

---

## 1. Proje Özeti ve İş Senaryosu
Bu doküman, endüstriyel makine üretimi yapan bir işletmenin (**Hidrolik Pres HP-200**, **Konveyör Tahrik Modülü KM-50** ve **Otomasyon Panosu KP-10**) temel ERP süreçlerini uçtan uca izlemek için kurgulanan **MS SQL Server**, **Power BI** ve **Excel MRP** mimarisinin iş kurallarını ve teknik gereksinimlerini tanımlar.

İşletme, dış tedarikçilerden satın aldığı kritik bileşenleri (rulman, hidrolik valf, PLC kartı, güç kaynağı) hem kendi üretim hatlarında makine montajında kullanmakta hem de mevcut müşterilerine yedek parça olarak sevk etmektedir. Proje üç ana süreç hattını kapsar:

1. **Tedarikten Ödemeye (P2P / MM–QM):** Tedarikçi teslimat gecikmelerinin ve mal kabul aşamasındaki kalite red oranlarının izlenmesi.
2. **Üretimden Stoğa (M2S / PP & MRP):** Üretim sarfiyatı ile fire miktarlarının takibi ve ürün ağacına (BOM) dayalı 4 haftalık zaman fazlı malzeme ihtiyaç planlamasının (MRP) yapılması.
3. **Siparişten Tahsilata (O2C / SD–EWM):** Müşteri siparişlerinin depo hazırlık sürelerinin ve zamanında/eksiksiz teslimat (**OTIF**) performansının ölçülmesi.

---

## 2. Organizasyonel Yapı ve Depo Rolleri (EWM Mimarisi)
Fiziksel stok hareketleri ile modül sorumluluklarını ayırmak amacıyla sistemde dört depo tanımlanmıştır:

| Depo Adı | İlgili Modüller | Fonksiyonel Rolü |
|---|---|---|
| **Aksaray Ana Hammadde Deposu** | MM, QM | Tedarikçilerden gelen bileşenlerin mal kabulü ve kalite kontrol alanı |
| **Konya Üretim ve Montaj Deposu** | PP | İş emirlerine bağlı üretim sarfı, montaj ve fire kayıt alanı |
| **Aksaray Mamul ve Sevkiyat Deposu** | SD, EWM | Bitmiş makinelerin depolanması, toplama (picking) ve müşteri sevkiyatı |
| **Ankara Yedek Parça ve Sarf Deposu** | SD, EWM | Rulman, valf, PLC ve kablo seti gibi yedek parçaların hızlı sevkiyat merkezi |

> **İş Kuralı (Depo Filtreleme):** Hammadde ve üretim depoları yalnızca fabrika içi süreçlerde kullanılır, son müşteriye doğrudan çıkış yapmaz. Bu nedenle Satış ve Sevkiyat (SD–EWM) raporundaki depo filtresi yalnızca fiili sevkiyat yapan **Aksaray Mamul ve Sevkiyat** ile **Ankara Yedek Parça ve Sarf** depolarıyla sınırlandırılmıştır.

---

## 3. Veri Modeli Mimarisi (Yıldız Şema / Star Schema)
Power BI tarafında doğru filtreleme akışını korumak ve çift yönlü ilişki kaynaklı hesaplama hatalarını önlemek amacıyla tek yönlü (`1:*`) ilişkilerden oluşan **Yıldız Şema** kurulmuştur.

### 3.1. Boyut Tabloları (Dimensions)
* **`Dim_Malzemeler`:** Malzeme kodu, adı, grubu, ölçü birimi, standart birim maliyet, emniyet stoğu (`EmniyetStogu`) ve ana veri parametresi olarak yeniden sipariş noktası (`YenidenSiparisNoktasi`).
* **`Dim_Tedarikciler`:** Tedarikçi kodu, adı, kategorisi, şehir ve ödeme vadesi.
* **`Dim_Depolar`:** Depo kodu, adı ve lokasyon (şehir) bilgisi.
* **`Dim_Musteriler`:** Müşteri kodu, adı, şehir ve müşteri segmenti (*Bayi / Distribütör*, *Endüstriyel Son Kullanıcı*, *OEM Üretici*).

### 3.2. Hareket Görünümleri (Fact Views)
* **`vw_Satinalma_MalKabul`:** Satınalma siparişleri, beklenen ve gerçekleşen teslimat tarihleri, gecikme günü, gelen miktar ve kalite red miktarları.
* **`vw_Uretim_Tuketim`:** Üretim sarf tarihleri, depo bazlı tüketim miktarları ve fire kayıtları.
* **`vw_Satis_Sevkiyat_OTIF`:** Müşteri satış siparişleri (`SatisSiparisNo`), teslimat belgeleri, depo toplama süreleri (saat), sevk miktarları, eksik teslimatlar ve OTIF bayrakları.

---

## 4. Temel İş Kuralları ve KPI Tanımları

### 4.1. Satınalma ve Kalite (MM–QM)
* **Tedarikçi Gecikme Günü:** Gerçekleşen mal kabul tarihi ile beklenen teslimat tarihi arasındaki gün farkıdır. Erken teslimatlar `0` gün gecikme olarak kaydedilir.
* **Kalite Red Oranı (%):**

$$\text{Kalite Red Oranı} = \frac{\sum \text{KaliteRedMiktari}}{\sum \text{GelenMiktar}} \times 100$$

### 4.2. Satış, Depo ve Sevkiyat (SD–EWM)
* **Toplam Gerçekleşen Ciro (₺):** Yalnızca fiilen sevk edilen miktarlar üzerinden hesaplanır ($\sum \text{GerceklesenCiro}$).
* **Zamanında Teslimat (`ZamanindaMi`):** Gerçekleşen sevk tarihi $\le$ Talep edilen teslim tarihi ise `1`, aksi halde `0`.
* **Tam Teslimat (`TamMi`):** Eksik teslimat miktarı $= 0$ (Sevk miktarı $=$ Sipariş miktarı) ise `1`, aksi halde `0`.
* **OTIF (On-Time In-Full) Durumu:** Bir müşteri siparişinin OTIF sayılabilmesi için hem zamanında hem de eksiksiz sevk edilmesi gerekir:

```math
\text{OTIF Durumu} = \begin{cases} 1, & \text{eğer } \text{ZamanindaMi} = 1 \text{ ve } \text{TamMi} = 1 \\ 0, & \text{diğer durumlarda} \end{cases}
```

* **OTIF Oranı (%):**

```math
\text{OTIF Oranı} = \frac{\text{OTIF Durumu} = 1 \text{ Olan Sevkiyat Sayısı}}{\text{Toplam Tamamlanmış Sevkiyat Sayısı}} \times 100
```

* **Ort. Depo Toplama Süresi (Saat):** Müşteri satış siparişinin depo ekibinin ekranına düşmesinden, ürünlerin raflardan toplanıp paketlenerek sevkiyat rampasına hazır bırakılmasına kadar geçen ortalama süredir (`AVERAGE(ToplamaSuresiSaat)`).

### 4.3. Açık Sipariş ve Referans Bütünlüğü Kuralı
Henüz depo ataması yapılmamış ve sevkiyatı başlamamış açık müşteri siparişlerinde (örneğin `SO-2026-015`) `DepoID` alanı `NULL` olarak tutulur. Bu kayıtlar:
* Fiili çıkış yapılmadığı için gerçekleşen ciroya (`0 ₺`) ve OTIF oranına dahil edilmez.
* Karşılanmamış talep olduğu için `Toplam Eksik Teslimat` metriğinde görünerek operasyon ekibine bekleyen iş yükünü gösterir.

---

## 5. Malzeme İhtiyaç Planlaması (MRP) Mimarisi ve Model Bulguları
Üretim planına bağlı stoksuz kalma (stock-out) riskini önlemek amacıyla Excel üzerinde 3 sekmeli dinamik bir **Zaman Fazlı MRP Modeli** (`06_MRP_Net_Ihtiyac_Modeli.xlsx`) geliştirilmiştir:

1. **`1_BOM_ve_Parametreler`:** Üç ana makinenin ürün ağacı (BOM) bileşen katsayılarını, mevcut stok, emniyet stoğu, tedarik süresi (1–2 hafta), sipariş katı (**MOQ**) ve standart birim maliyet parametrelerini tutar.
2. **`2_MPS_Brut_Ihtiyac`:** 4 haftalık Ana Üretim Planını (MPS — toplam 55 adet HP-200, 75 adet KM-50 ve 45 adet KP-10) BOM katsayılarıyla çarparak bileşen bazlı haftalık brüt ihtiyaçları patlatır.
3. **`3_MRP_Net_Ihtiyac`:** 4 haftalık toplam satınalma bütçesini hesaplar ve etkileşimli bileşen seçimiyle haftalık zaman fazlı sipariş açılış planını üretir.

### 5.1. MRP Hesaplama Kuralları
SQL ana verisindeki `YenidenSiparisNoktasi` alanı statik stok kontrolleri için referans olarak saklanırken, haftalık zaman fazlı MRP motoru doğrudan aşağıdaki kurallarla çalışır:

* **Net İhtiyaç Denklemi:**

$$\text{Net İhtiyaç} = \max\Big(0,\; \text{Brüt İhtiyaç} + \text{Emniyet Stoğu} - (\text{Eldeki Stok} + \text{Açık Satınalma Siparişleri})\Big)$$

* **MOQ Yuvarlama (Sipariş Katı):** $\text{Net İhtiyaç} > 0$ olduğunda, planlanan teslimat miktarı tedarikçinin minimum sipariş katına (MOQ) yukarı yuvarlanır (`YUKARIYUVARLA`).
* **Tedarik Süresi Kaydırması (Lead Time Offset):** Hesaplanan teslimatlar, bileşenin tedarik süresine göre 1 veya 2 hafta geriye kaydırılarak **Sipariş Açılış Haftası** belirlenir.

### 5.2. 4 Haftalık MRP Analiz Özeti

| Bileşen Kodu | Bileşen Adı | 4 Haftalık Brüt | Net İhtiyaç | MOQ | Önerilen Sipariş | Tahmini Bütçe (₺) | Aksiyon |
|---|---|---:|---:|---:|---:|---:|---|
| `MZ-1005` | Konik Makaralı Rulman 32008 | 410 | 310 | 50 | 350 | ₺297.500 | **SATINALMA AÇ** |
| `MZ-1006` | Hidrolik Kontrol Valfi 24V | 240 | 190 | 25 | 200 | ₺480.000 | **SATINALMA AÇ** |
| `MZ-1007` | PLC Kontrol Kartı v4 | 220 | 180 | 20 | 180 | ₺1.170.000 | **SATINALMA AÇ** |
| `MZ-1008` | Güç Kaynağı ve Kablo Seti | 175 | 0 | 30 | 0 | ₺0 | **STOK YETERLİ** |

* **Toplam Planlanan Satınalma Bütçesi:** **₺1.947.500** (Bütçenin %60'ı yüksek birim maliyetli `MZ-1007` PLC Kontrol Kartı alımından kaynaklanmaktadır).
* **Kritik Zamanlama Bulgusu:** Tedarik süresi 2 hafta olan bileşenlerde (örneğin `MZ-1006` Hidrolik Kontrol Valfi), 2. haftadaki üretim açığını kapatabilmek için **Hafta 0 (Bugün)** itibarıyla 75 adetlik acil satınalma siparişi açılması gerekmektedir.

---

## 6. Raporlama ve Kullanıcı Arayüzü Gereksinimleri
* **Power BI — Sayfa 1 (`Tedarik & Üretim`):** Tedarikçi bazlı gecikme ve kalite red kırılımları, üretim sarf/fire takibi ve satınalma detay tablosu.
* **Power BI — Sayfa 2 (`Satış & Sevkiyat`):** Üst bantta 4 ana KPI kartı (Gerçekleşen Ciro, OTIF %, Ort. Toplama Süresi, Eksik Teslimat), orta bölümde müşteri cirosu ve ürün bazlı sevk/eksik karşılaştırması, alt bölümde `OTIF` sütunu koşullu biçimlendirilmiş (`0` kırmızı, `1` yeşil) sipariş detay tablosu ile Müşteri Segmenti ve aktif sevkiyat depoları dilimleyicileri.
* **Excel — Dinamik MRP Ekranı (`3_MRP_Net_Ihtiyac`):** Üst bölümde 4 haftalık toplu aksiyon (`SATINALMA AÇ` / `STOK YETERLİ`) ve bütçe özeti; alt bölümde `B9` açılır listesi üzerinden seçilen bileşene göre emniyet stoğu, tedarik süresi, MOQ, haftalık kapanış stoğu ve zaman kaydırmalı sipariş açılış takvimini anlık güncelleyen etkileşimli çalışma alanı.
