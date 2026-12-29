-- =====================================================
-- İstanbul Trafik Yoğunluğu ve Yağış İlişkisi (SQL / PostgreSQL)
-- Soru: Yağmurlu günlerde İstanbul trafiği daha yoğun mu?
-- Veri: günlük trafik indeksi (2015-08-06 / 2024-10-18)
--       + Open-Meteo günlük hava verisi (İstanbul)
-- =====================================================


-- ADIM 1: Ham trafik tablosu
-- CSV (traffic_index.csv) pgAdmin ile içeri alınır (Header = Yes)
CREATE TABLE traffic_index (
    trafficindexdate TEXT,
    minimum_traffic_index INTEGER,
    maximum_traffic_index INTEGER,
    average_traffic_index NUMERIC
);

-- Kontrol: 3332 satır gelmeli
SELECT COUNT(*) FROM traffic_index;


-- ADIM 2: Tarihi temizle (yazıdan gerçek tarihe çevir)
CREATE TABLE traffic_index_temiz AS
SELECT
    LEFT(trafficindexdate, 10)::date AS tarih,
    minimum_traffic_index AS min_indeks,
    maximum_traffic_index AS max_indeks,
    ROUND(average_traffic_index, 1) AS ort_indeks
FROM traffic_index;


-- ADIM 3: Günlük hava tablosu
-- CSV (Open-Meteo, üstteki 2 konum satırı silinmiş hali) içeri alınır
CREATE TABLE hava_gunluk (
    tarih DATE,
    sicaklik NUMERIC,   -- günlük ortalama sıcaklık (°C)
    yagis NUMERIC,      -- günlük toplam yağış (mm)
    ruzgar NUMERIC      -- günlük en yüksek rüzgar hızı (km/sa)
);

-- Kontrol: 3362 satır gelmeli
SELECT COUNT(*) FROM hava_gunluk;


-- ADIM 4: İki tabloyu tarih üzerinden birleştir
CREATE TABLE trafik_hava AS
SELECT
    t.tarih,
    t.ort_indeks,
    t.max_indeks,
    h.sicaklik,
    h.yagis,
    h.ruzgar
FROM traffic_index_temiz t
JOIN hava_gunluk h ON t.tarih = h.tarih;

-- Kontrol: 3332 satır
SELECT COUNT(*) FROM trafik_hava;


-- ANALİZ 1: Yağışlı ve kuru günler (tüm günler)
SELECT
    CASE WHEN yagis > 0.5 THEN 'Yağışlı' ELSE 'Kuru' END AS durum,
    COUNT(*) AS gun_sayisi,
    ROUND(AVG(ort_indeks), 1) AS ortalama_trafik_indeksi
FROM trafik_hava
GROUP BY 1;


-- ANALİZ 2: Sadece hafta içi (Pazartesi-Cuma)
SELECT
    CASE WHEN yagis > 0.5 THEN 'Yağışlı' ELSE 'Kuru' END AS durum,
    COUNT(*) AS gun_sayisi,
    ROUND(AVG(ort_indeks), 1) AS ortalama_trafik_indeksi
FROM trafik_hava
WHERE EXTRACT(ISODOW FROM tarih) BETWEEN 1 AND 5
GROUP BY 1;


-- ANALİZ 3: Hafta içi, pandemi yılları (2020-2021) hariç
SELECT
    CASE WHEN yagis > 0.5 THEN 'Yağışlı' ELSE 'Kuru' END AS durum,
    COUNT(*) AS gun_sayisi,
    ROUND(AVG(ort_indeks), 1) AS ortalama_trafik_indeksi
FROM trafik_hava
WHERE EXTRACT(ISODOW FROM tarih) BETWEEN 1 AND 5
  AND EXTRACT(YEAR FROM tarih) NOT IN (2020, 2021)
GROUP BY 1;


-- ANALİZ 4: Yağış şiddetine göre (hafta içi, 2020-2021 hariç)
SELECT
    CASE
        WHEN yagis <= 0.5 THEN '1-Kuru'
        WHEN yagis <= 5   THEN '2-Hafif'
        WHEN yagis <= 15  THEN '3-Orta'
        ELSE '4-Şiddetli'
    END AS yagis_sinifi,
    COUNT(*) AS gun_sayisi,
    ROUND(AVG(ort_indeks), 1) AS ortalama_trafik_indeksi
FROM trafik_hava
WHERE EXTRACT(ISODOW FROM tarih) BETWEEN 1 AND 5
  AND EXTRACT(YEAR FROM tarih) NOT IN (2020, 2021)
GROUP BY 1
ORDER BY 1;


-- ANALİZ 5: Mevsim kontrolü, sadece kış (Aralık-Ocak-Şubat)
SELECT
    CASE WHEN yagis > 0.5 THEN 'Yağışlı' ELSE 'Kuru' END AS durum,
    COUNT(*) AS gun_sayisi,
    ROUND(AVG(ort_indeks), 1) AS ortalama_trafik_indeksi
FROM trafik_hava
WHERE EXTRACT(ISODOW FROM tarih) BETWEEN 1 AND 5
  AND EXTRACT(YEAR FROM tarih) NOT IN (2020, 2021)
  AND EXTRACT(MONTH FROM tarih) IN (12, 1, 2)
GROUP BY 1;
