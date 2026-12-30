# İstanbul Trafik Yoğunluğu ve Yağış İlişkisi

SQL (PostgreSQL) ile yaptığım bir veri analizi projesi.

## Soru
Yağmurlu günlerde İstanbul trafiği daha yoğun mu?

## Veri
- **Trafik:** İstanbul günlük trafik indeksi ([`traffic_index.csv`](https://data.ibb.gov.tr/dataset/b3fbb6ce-03a5-4777-8c6c-111c73775523/resource/ba47eacb-a4e1-441c-ae51-0e622d4a18e2/download/traffic_index.csv)), İBB Açık Veri Portalı, 6 Ağustos 2015 – 18 Ekim 2024, 3332 gün. İndeks ne kadar yüksekse trafik o kadar yoğun.
- **Hava durumu:** [Open-Meteo](https://open-meteo.com/) günlük hava verisi (İstanbul): ortalama sıcaklık, toplam yağış, en yüksek rüzgar hızı.

## Yöntem
1. İki CSV dosyasını PostgreSQL'e (pgAdmin) yükledim.
2. Trafik tablosundaki tarih metnini gerçek tarihe çevirdim.
3. İki tabloyu `tarih` üzerinden `JOIN` ile birleştirdim.
4. Yağış > 0,5 mm olan günleri "yağışlı", diğerlerini "kuru" kabul ettim.
5. Sonucu bozabilecek etkileri sırayla kontrol ettim: hafta sonu, pandemi yılları (2020-2021), mevsim.

Tüm sorgular: [`istanbul_trafik_hava.sql`](istanbul_trafik_hava.sql)

## Bulgular

| Karşılaştırma | Kuru | Yağışlı | Fark |
|---|---|---|---|
| Tüm günler | 27.0 | 29.5 | +2.5 |
| Sadece hafta içi | 29.2 | 32.1 | +2.9 |
| Hafta içi, 2020-2021 hariç | 29.4 | 32.1 | +2.7 |
| Hafta içi, 2020-2021 hariç, sadece kış | 30.5 | 33.9 | +3.4 |

Yağış şiddetine göre (hafta içi, 2020-2021 hariç):

| Yağış sınıfı | Gün sayısı | Ortalama trafik indeksi |
|---|---|---|
| Kuru (≤ 0,5 mm) | 1230 | 29.4 |
| Hafif (≤ 5 mm) | 401 | 31.0 |
| Orta (≤ 15 mm) | 165 | 33.5 |
| Şiddetli (> 15 mm) | 62 | 35.8 |

## Sonuç
Yağışlı günlerde trafik yoğunluğu kuru günlere göre yaklaşık **%9-11** daha yüksek. Yağış şiddeti arttıkça fark büyüyor: şiddetli yağmurlu günlerde yaklaşık **%22**. Fark hafta içi, pandemi yılları hariç ve sadece kış aylarında da devam ediyor.

## Sınırlar
- Bu bir **ilişki**; yağmurun trafiği artırdığını kesin olarak kanıtlamıyor.
- Hava verisi günlük toplam yağış; yağmurun gün içinde hangi saatte yağdığı bilinmiyor.
- Şiddetli yağmur grubu küçük (62 gün), o değer daha oynak olabilir.
- "Yağışlı" için 0,5 mm eşiği kullandım; eşik değişirse sonuçlar biraz oynar.

## Kullanılan araçlar
PostgreSQL, pgAdmin 4, Excel (grafik)
