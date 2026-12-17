-- ============================================================================
-- V2 RAPORLAMA VIEW: SATIÞ, DEPO TOPLAMA VE OTIF PERFORMANS GÖRÜNÜMÜ
-- ============================================================================
CREATE OR ALTER VIEW vw_Satis_Sevkiyat_OTIF AS
SELECT
    ss.SatisSiparisID,
    ss.SatisSiparisNo,
    ss.MusteriID,
    ss.MalzemeID,
    sv.DepoID,
    ss.SiparisTarihi,
    ss.TalepTeslimTarihi,
    sv.TeslimatNo,
    sv.GerceklesenSevkTarihi,
    sv.ToplamaSuresiSaat,
    sv.NakliyeFirmasi,
    ss.SiparisDurumu,
    ss.SiparisMiktari,
    ISNULL(sv.SevkMiktari, 0) AS SevkMiktari,
    (ss.SiparisMiktari - ISNULL(sv.SevkMiktari, 0)) AS EksikTeslimatMiktari,
    ss.BirimSatisFiyati,
    CAST(ss.SiparisMiktari * ss.BirimSatisFiyati AS DECIMAL(18,2)) AS ToplamSiparisTutari,
    CAST(ISNULL(sv.SevkMiktari, 0) * ss.BirimSatisFiyati AS DECIMAL(18,2)) AS GerceklesenCiro,
    CASE
        WHEN sv.GerceklesenSevkTarihi IS NULL THEN NULL
        WHEN sv.GerceklesenSevkTarihi > ss.TalepTeslimTarihi THEN DATEDIFF(DAY, ss.TalepTeslimTarihi, sv.GerceklesenSevkTarihi)
        ELSE 0
    END AS TeslimatGecikmeGunu,
    -- 1. Zamanýnda Teslimat (On-Time)
    CASE
        WHEN sv.GerceklesenSevkTarihi IS NULL THEN NULL
        WHEN sv.GerceklesenSevkTarihi <= ss.TalepTeslimTarihi THEN 1
        ELSE 0
    END AS ZamanindaMi,
    -- 2. Tam Teslimat (In-Full)
    CASE
        WHEN sv.GerceklesenSevkTarihi IS NULL THEN NULL
        WHEN ISNULL(sv.SevkMiktari, 0) >= ss.SiparisMiktari THEN 1
        ELSE 0
    END AS TamMi,
    -- 3. OTIF (On-Time In-Full: Hem Zamanýnda Hem Tam Teslimat)
    CASE
        WHEN sv.GerceklesenSevkTarihi IS NULL THEN NULL
        WHEN sv.GerceklesenSevkTarihi <= ss.TalepTeslimTarihi AND ISNULL(sv.SevkMiktari, 0) >= ss.SiparisMiktari THEN 1
        ELSE 0
    END AS OTIF_Durumu
FROM Fact_SatisSiparisleri ss
LEFT JOIN Fact_Sevkiyatlar sv ON ss.SatisSiparisID = sv.SatisSiparisID;
GO