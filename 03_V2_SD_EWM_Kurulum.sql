-- ============================================================================
-- V2 KURULUM: MAMUL EKLEMELERÝ, SD (SATIÞ) VE EWM (DEPO/SEVKÝYAT) TABLOLARI
-- ============================================================================

-- 1. Mevcut Dim_Malzemeler Tablosuna 3 Adet Nihai Mamul Ekleme (BOM Temeli)
INSERT INTO Dim_Malzemeler (MalzemeKodu, MalzemeAdi, MalzemeGrubu, OlcuBirimi, EmniyetStogu, YenidenSiparisNoktasi, StandartBirimMaliyet)
VALUES
('MZ-1011', N'Endüstriyel Hidrolik Pres Ünitesi HP-200', N'Mamul', 'ADET', 15, 25, 18500.00),
('MZ-1012', N'Aðýr Hizmet Konveyör Tahrik Modülü KM-50', N'Mamul', 'ADET', 30, 50, 6400.00),
('MZ-1013', N'Otomasyon Kontrol Panosu Kabini KP-10', N'Mamul', 'ADET', 20, 35, 9200.00);

-- 2. Mevcut Dim_Depolar Tablosuna Mamul ve Sevkiyat Deposu Ekleme
INSERT INTO Dim_Depolar (DepoKodu, DepoAdi, Sehir)
VALUES ('DP04', N'Aksaray Mamul ve Sevkiyat Deposu', N'Aksaray');
GO

-- 3. Müþteri Ana Veri Tablosu (SD)
CREATE TABLE Dim_Musteriler (
    MusteriID INT IDENTITY(1,1) PRIMARY KEY,
    MusteriKodu VARCHAR(20) NOT NULL UNIQUE,
    MusteriAdi NVARCHAR(150) NOT NULL,
    Sehir NVARCHAR(50) NOT NULL,
    MusteriSegmenti NVARCHAR(50) NOT NULL
);

-- 4. Müþteri Satýþ Sipariþleri Tablosu (SD)
CREATE TABLE Fact_SatisSiparisleri (
    SatisSiparisID INT IDENTITY(1,1) PRIMARY KEY,
    SatisSiparisNo VARCHAR(25) NOT NULL UNIQUE,
    MusteriID INT NOT NULL FOREIGN KEY REFERENCES Dim_Musteriler(MusteriID),
    MalzemeID INT NOT NULL FOREIGN KEY REFERENCES Dim_Malzemeler(MalzemeID),
    SiparisTarihi DATE NOT NULL,
    TalepTeslimTarihi DATE NOT NULL,
    SiparisMiktari INT NOT NULL,
    BirimSatisFiyati DECIMAL(18,2) NOT NULL,
    SiparisDurumu NVARCHAR(30) NOT NULL
);

-- 5. Depo Toplama ve Sevkiyat Tablosu (EWM)
CREATE TABLE Fact_Sevkiyatlar (
    SevkiyatID INT IDENTITY(1,1) PRIMARY KEY,
    TeslimatNo VARCHAR(25) NOT NULL UNIQUE,
    SatisSiparisID INT NOT NULL FOREIGN KEY REFERENCES Fact_SatisSiparisleri(SatisSiparisID),
    DepoID INT NOT NULL FOREIGN KEY REFERENCES Dim_Depolar(DepoID),
    ToplamaSuresiSaat DECIMAL(5,1) NOT NULL,
    GerceklesenSevkTarihi DATE NOT NULL,
    SevkMiktari INT NOT NULL,
    NakliyeFirmasi NVARCHAR(80) NOT NULL
);
GO

-- 6. Müþteri Örnek Verileri
INSERT INTO Dim_Musteriler (MusteriKodu, MusteriAdi, Sehir, MusteriSegmenti) VALUES
('MS-101', N'Anadolu Aðýr Sanayi A.Þ.', N'Konya', N'OEM Üretici'),
('MS-102', N'Marmara Otomasyon ve Makina Ltd.', N'Bursa', N'OEM Üretici'),
('MS-103', N'Baþkent Endüstriyel Ekipman A.Þ.', N'Ankara', N'Bayi / Distribütör'),
('MS-104', N'Ege Metalurji ve Pres Sistemleri', N'Ýzmir', N'Endüstriyel Son Kullanýcý'),
('MS-105', N'Çukurova Lojistik ve Konveyör A.Þ.', N'Adana', N'Endüstriyel Son Kullanýcý'),
('MS-106', N'Trakya Teknik Makina Tedarik', N'Tekirdað', N'Bayi / Distribütör');

-- 7. Satýþ Sipariþleri Örnek Verileri (Mamul + Yedek Parça Satýþlarý)
INSERT INTO Fact_SatisSiparisleri (SatisSiparisNo, MusteriID, MalzemeID, SiparisTarihi, TalepTeslimTarihi, SiparisMiktari, BirimSatisFiyati, SiparisDurumu) VALUES
('SO-2026-001', 1, 11, '2026-09-02', '2026-09-12', 12, 24500.00, N'Tamamlandý'),
('SO-2026-002', 2, 13, '2026-09-05', '2026-09-15', 20, 12400.00, N'Tamamlandý'),
('SO-2026-003', 3, 12, '2026-09-10', '2026-09-18', 35, 8600.00,  N'Tamamlandý'),
('SO-2026-004', 4, 11, '2026-09-14', '2026-09-24', 8,  24500.00, N'Tamamlandý'),
('SO-2026-005', 5, 12, '2026-09-18', '2026-09-28', 40, 8600.00,  N'Kýsmi Sevk'),
('SO-2026-006', 6, 5,  '2026-09-22', '2026-09-29', 60, 2450.00,  N'Tamamlandý'),
('SO-2026-007', 1, 13, '2026-10-01', '2026-10-10', 15, 12400.00, N'Tamamlandý'),
('SO-2026-008', 2, 11, '2026-10-04', '2026-10-14', 10, 24500.00, N'Tamamlandý'),
('SO-2026-009', 3, 7,  '2026-10-08', '2026-10-15', 25, 5500.00,  N'Kýsmi Sevk'),
('SO-2026-010', 4, 12, '2026-10-12', '2026-10-22', 30, 8600.00,  N'Tamamlandý'),
('SO-2026-011', 5, 11, '2026-10-19', '2026-10-29', 14, 24500.00, N'Tamamlandý'),
('SO-2026-012', 6, 13, '2026-10-25', '2026-11-04', 18, 12400.00, N'Kýsmi Sevk'),
('SO-2026-013', 1, 12, '2026-11-02', '2026-11-12', 50, 8600.00,  N'Tamamlandý'),
('SO-2026-014', 2, 6,  '2026-11-06', '2026-11-13', 120, 440.00,  N'Tamamlandý'),
('SO-2026-015', 3, 11, '2026-11-15', '2026-11-28', 10, 24500.00, N'Açýk');

-- 8. Sevkiyat ve Depo Toplama Örnek Verileri (Zamanýnda, Gecikmeli ve Kýsmi Teslimat Senaryolarý)
INSERT INTO Fact_Sevkiyatlar (TeslimatNo, SatisSiparisID, DepoID, ToplamaSuresiSaat, GerceklesenSevkTarihi, SevkMiktari, NakliyeFirmasi) VALUES
('DN-8001', 1,  4, 3.5, '2026-09-11', 12, N'Aras Kurumsal Lojistik'),   -- Zamanýnda & Tam (OTIF: 1)
('DN-8002', 2,  4, 4.0, '2026-09-15', 20, N'Mars Lojistik'),            -- Zamanýnda & Tam (OTIF: 1)
('DN-8003', 3,  4, 6.5, '2026-09-21', 35, N'Ekol Lojistik'),            -- 3 Gün Gecikmeli & Tam (OTIF: 0)
('DN-8004', 4,  4, 3.0, '2026-09-23', 8,  N'Aras Kurumsal Lojistik'),   -- Zamanýnda & Tam (OTIF: 1)
('DN-8005', 5,  4, 5.0, '2026-09-28', 32, N'Mars Lojistik'),            -- Zamanýnda ama Eksik: 32/40 (OTIF: 0)
('DN-8006', 6,  3, 2.0, '2026-09-29', 60, N'Yurtiçi Kurumsal'),         -- Yedek Parça Deposundan Tam (OTIF: 1)
('DN-8007', 7,  4, 4.2, '2026-10-09', 15, N'Ekol Lojistik'),            -- Zamanýnda & Tam (OTIF: 1)
('DN-8008', 8,  4, 7.8, '2026-10-18', 10, N'Aras Kurumsal Lojistik'),   -- 4 Gün Gecikmeli & Tam (OTIF: 0)
('DN-8009', 9,  3, 3.5, '2026-10-17', 20, N'Yurtiçi Kurumsal'),         -- Hem Gecikmeli Hem Eksik: 20/25 (OTIF: 0)
('DN-8010', 10, 4, 3.8, '2026-10-21', 30, N'Mars Lojistik'),            -- Zamanýnda & Tam (OTIF: 1)
('DN-8011', 11, 4, 4.5, '2026-10-29', 14, N'Ekol Lojistik'),            -- Zamanýnda & Tam (OTIF: 1)
('DN-8012', 12, 4, 5.5, '2026-11-04', 15, N'Aras Kurumsal Lojistik'),   -- Zamanýnda ama Eksik: 15/18 (OTIF: 0)
('DN-8013', 13, 4, 4.0, '2026-11-11', 50, N'Mars Lojistik'),            -- Zamanýnda & Tam (OTIF: 1)
('DN-8014', 14, 3, 1.8, '2026-11-12', 120, N'Yurtiçi Kurumsal');        -- Zamanýnda & Tam (OTIF: 1)
GO