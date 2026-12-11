# ALAZ – Sentetik helikopter kokpit gürültüsü

TUSAŞ LIFT UP programındaki ALAZ ekibinin (helikopter iç haberleşmesi için yapay zekâ tabanlı gürültü bastırma) demo çalışması. Bu depo, GÖKBEY'e benzeyen sentetik kokpit gürültüsü üretir ve onu temiz konuşmayla karıştırır. Gürültü bastırma yöntemleri bu sesler üzerinde denenecek.

![Uçuş senaryosu](ornekler/gokbey_ucus.png)

## Neden sentetik gürültü?

- Gerçek uçuş kayıtlarında temiz konuşma yok. Bu yüzden bir yöntemin anlaşılırlığı ne kadar artırdığı ölçülemez. Sentetik gürültüyü temiz konuşmayla biz karıştırınca referans elimizde olur ve STOI hesaplanabilir.
- Her bileşen ayrı açılıp kapatılabilir. Hangi yöntemin hangi gürültüye iyi geldiği ayrı ayrı görülür.
- Gerçek kayıtlar gizli. Bu kod hiçbir gerçek veri kullanmaz.

## Bileşenler

| Bileşen | Değer | Dayanak | Problem |
|---|---|---|---|
| Dişli kenetlenme tonları | 980, 1960, 2940 ve 2012 Hz (Black Hawk örneği) | L93, L05 | P1 |
| Rotorun tonları dalgalandırması | 26,1 Hz (313,66 dev/dk, 5 pal) | L96, L05 | P1 |
| Devir | Uçuşta %97–103, yerde ~%70 | L97, danışman | P4 |
| Kuyruk rotoru | 99,8 Hz ve katları (1497 dev/dk, 4 pal) | L96 | P3 |
| Motor tonları | 738 ve 902 Hz (H120 örneği) | L19 | P7 |
| Geniş bant | Hava akışı 150–500 Hz ve pembe gürültü | L19 | P8 |
| Hat bandı | 300–3000 Hz (M-87 mikrofon) | L67, L81 | S6 |

L kodları ekibin literatür matrisindeki kaynaklar (aşağıda), P kodları problem listesindeki problemler, S6 iç haberleşme zinciri araştırma sorusu.

## Senaryolar

| Senaryo | Devir | Ne gösterir |
|---|---|---|
| `ucus` | %100 | İleri uçuştaki gürültü |
| `yer` | %70 | Yer çalıştırma; dişli tonu 980 Hz'den 686 Hz'e iner |
| `kayma` | 10 s'de %97 → %103 | Devir kayınca tonlar da kayar; sabit bir çentik süzgeç tonu ıskalar |

![Devir kayması](ornekler/gokbey_kayma.png)

## Kullanım

MATLAB'da (araç kutusu gerekmez) ya da GNU Octave'da bu klasöre geçin:

```matlab
gokbey_gurultu('ucus')                                   % gokbey_ucus.wav ve .png yazar
karistir('konusma.wav', 'gokbey_ucus.wav', 0, 'ucus_0dB') % 0 dB SNR'da karıştırır
```

`karistir` iki dosya yazar: `ucus_0dB_gurultulu.wav` yönteme girecek ses, `ucus_0dB_temiz.wav` STOI için referans. Konuşma dosyası 16 kHz ve tek kanal olmalı. SNR 300–3000 Hz bandında hesaplanır. 0 ve 5 dB, L12'deki karşılaştırmanın koşulları.

| Dosya | Görevi |
|---|---|
| `gokbey_gurultu.m` | Gürültüyü üretir, WAV ve grafik yazar |
| `bant_sinirla.m` | Sesi 300–3000 Hz'e kısar (4. derece Butterworth, temel MATLAB ile) |
| `karistir.m` | Konuşmayı gürültüyle istenen SNR'da karıştırır |

## Doğrulama

GNU Octave 8.4 ile çalıştırıldı ve çıktı ölçüldü (11 Aralık 2026):

- Tonlar beklenen frekanslarda ve geniş bandın 12–24 dB üstünde. Literatürdeki aralık 10–30 dB (L79).
- Enerjinin %96'sı 300–3000 Hz bandında.
- `kayma` senaryosunda 980 Hz'lik ton 952 Hz'den 1008 Hz'e kayıyor.
- `karistir` sahte bir konuşma sinyaliyle denendi. Hedef SNR 0 ve 5 dB, ölçülen 0,00 ve 5,00 dB.

## Varsayımlar ve sınırlar

- Dişli ve motor tonu frekansları GÖKBEY'in değil, başka helikopterlerin örnekleri. GÖKBEY'inki yayımlanmamış.
- Bileşenlerin birbirine göre seviyeleri, rotor dalgalanmasının derinliği ve yer senaryosundaki hava akışı seviyesi varsayım.
- Kodda bu değerler `VARSAYIM` diye işaretli. GÖKBEY kaydı ya da danışman bilgisi gelince güncellenecek.

## Yol haritası

1. Gürültü üreteci (bu depo)
2. Çentik süzgeç (P1) ve spektral çıkarma (P8)
3. STOI ile ölçüm, 0 ve 5 dB SNR
4. Yöntemlerin gecikmesi (10 ms sınırı)

## Gizlilik

Gerçek TUSAŞ kayıtları ve onlardan türetilen değerler bu depoya konmaz. `.gitignore` bütün ses dosyalarını dışarıda tutar. Örnek sesler depoda yok, kod her seferinde aynısını üretir.

## Kaynaklar

| Kod | Kaynak |
|---|---|
| L05 | Scheidler, Asnani (2016). A review of noise and vibration control technologies for rotorcraft transmissions. INTER-NOISE 2016. |
| L12 | Hu, Loizou (2007). A comparative intelligibility study of single-microphone noise reduction algorithms. JASA 122(3). |
| L19 | Ernst, Sachau (2023). INTER-NOISE 2022, 265(6), 1761–1771. doi:10.3397/IN_2022_0249 |
| L67 | David Clark. H10-76 kulaklık (M-87/AIC mikrofon) veri sayfası. |
| L79 | Marze, d'Ambra (1978). Helicopter internal noise reduction research and development: application to the SA 360 and SA 365 Dauphin. NASA Langley. |
| L81 | Mayer (1982). Electronic voice communications improvements for Army aircraft. US Army AVRADCOM TR-81-E-1. |
| L93 | King, Saliba, Brock (1999). A comprehensive noise survey of the S-70A-9 Black Hawk helicopter. Aviat. Space Environ. Med. 70(2). |
| L96 | Kanlıoğlu (2018). Interior noise analysis of a rotary wing aircraft by hybrid statistical energy and finite element analysis. ODTÜ yüksek lisans tezi. |
| L97 | SHGM. Tip sertifikası veri sayfası TR.R.001, T625 (GÖKBEY), Rev. 00. |
