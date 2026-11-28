-- 1. Power BI Ýçin Satýnalma ve Mal Kabul Görünümü
CREATE OR ALTER VIEW vw_Satinalma_MalKabul AS
SELECT 
    s.SiparisID,
    s.SiparisNo,
    s.TedarikciID,
    s.MalzemeID,
    s.DepoID,
    s.SiparisTarihi,
    s.BeklenenTeslimTarihi,
    s.SiparisMiktari,
    s.BirimFiyat,
    CAST(s.SiparisMiktari * s.BirimFiyat AS DECIMAL(18,2)) AS ToplamSiparisTutari,
    mg.IrsaliyeNo,
    mg.GerceklesenTeslimTarihi,
    ISNULL(mg.GelenMiktar, 0) AS GelenMiktar,
    ISNULL(mg.KaliteRedMiktari, 0) AS KaliteRedMiktari,
    CASE 
        WHEN mg.GerceklesenTeslimTarihi IS NULL THEN NULL
        WHEN mg.GerceklesenTeslimTarihi > s.BeklenenTeslimTarihi THEN DATEDIFF(DAY, s.BeklenenTeslimTarihi, mg.GerceklesenTeslimTarihi)
        ELSE 0 
    END AS GecikmeGunu
FROM Fact_SatinalmaSiparisleri s
LEFT JOIN Fact_MalGirisleri mg ON s.SiparisID = mg.SiparisID;
GO

-- 2. Power BI Ýçin Üretim Tüketimi ve Fire Görünümü
CREATE OR ALTER VIEW vw_Uretim_Tuketim AS
SELECT 
    ut.TuketimID,
    ut.MalzemeID,
    ut.DepoID,
    ut.TuketimTarihi,
    CASE WHEN ut.HareketTuru = 'URETIM_SARF' THEN ut.TuketimMiktari ELSE 0 END AS UretimSarfMiktari,
    CASE WHEN ut.HareketTuru = 'FIRE' THEN ut.TuketimMiktari ELSE 0 END AS FireMiktari
FROM Fact_UretimTuketimleri ut;
GO