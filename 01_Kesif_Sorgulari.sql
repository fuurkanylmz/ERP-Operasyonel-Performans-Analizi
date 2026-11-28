-- 1. Tedarikçi Bazlý Sipariþ Adedi ve Toplam Satýnalma Tutarý Özeti
select t.TedarikciAdi 'Tedarikçi Adý', count(s.SiparisMiktari) 'Sipariþ Adedi',
cast(sum(s.SiparisMiktari * s.BirimFiyat) as decimal(18,2)) 'Toplam Tutar'
from Fact_SatinalmaSiparisleri s
join Dim_Tedarikciler t
on
t.TedarikciID = s.TedarikciID
group by t.TedarikciAdi
order by [Toplam Tutar] desc

-- 2. Malzeme Bazlý Gelen Miktar ve Kalite Red Analizi
select m.MalzemeAdi 'Malzeme Adý', ISNULL(SUM(mg.GelenMiktar), 0) 'Gelen Miktar', 
ISNULL(SUM(mg.KaliteRedMiktari), 0) 'Kalite Red Miktarý', 
CAST(SUM(mg.KaliteRedMiktari) * 100.0/NULLIF(SUM(mg.GelenMiktar),0) AS DECIMAL(5,2)) 'Kalite Red Oraný'
from Dim_Malzemeler m
LEFT JOIN Fact_SatinalmaSiparisleri s
on
m.MalzemeID = s.MalzemeID
LEFT JOIN Fact_MalGirisleri mg
on
mg.SiparisID = s.SiparisID
group by m.MalzemeAdi
order by SUM(mg.KaliteRedMiktari) desc

-- 3. Depo Bazlý Üretim Tüketimi ve Fire Analizi
select d.DepoAdi 'Depo Adý', 
SUM(CASE WHEN ut.HareketTuru = 'URETIM_SARF' THEN ut.TuketimMiktari ELSE 0 END) 'Toplam Üretim Tüketimi',
SUM(CASE WHEN ut.HareketTuru = 'FIRE' THEN ut.TuketimMiktari ELSE 0 END) 'Toplam Fire', 
CAST(SUM(CASE WHEN ut.HareketTuru = 'FIRE' THEN ut.TuketimMiktari ELSE 0 END) * 100.0/NULLIF(SUM(CASE WHEN ut.HareketTuru = 'URETIM_SARF' THEN ut.TuketimMiktari ELSE 0 END), 0) AS DECIMAL(5,2)) 'Fire Oraný'
from Dim_Depolar d
LEFT JOIN Fact_UretimTuketimleri ut
on
d.DepoID = ut.DepoID
group by d.DepoAdi
order by [Toplam Fire] desc;