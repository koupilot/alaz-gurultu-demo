# Loopback Gecikme Ölçüm Planı

> **Özet.** Demo defterindeki gecikme tablosu, yöntemlerin algoritmik gecikmesini hesapla veriyor; ses donanımının payını (3,7 ms) ise varsayıyor. Bu plan, kartta (Jetson / Raspberry Pi 5) gerçek gecikmenin nasıl ölçüleceğini tarif ediyor. Ölçüm kodu defterin 7. bölümünde (`ALAZ_gurultu_bastirma_demo.ipynb`).

---

## 1. Amaç

1. **Donanım gecikmesi:** ADC, giriş ve çıkış tamponu ile DAC'ın toplam gecikmesini ölçmek; defterdeki 3,7 ms varsayımının yerine gerçek değeri koymak.
2. **Klasik zincirin uçtan uca gecikmesi:** Çentik → bant geçiren zincirinin kartta toplam gecikmesini ölçmek; 10 ms sınırı ve 5 ms hedefiyle karşılaştırmak.
3. **İşlem süresi (RTF):** Her 10 ms'lik karenin 10 ms'den önce işlenip işlenmediğini kontrol etmek (Colab'da ton modeli 0,13 ms/kare).
4. **RNNoise karşılaştırması:** Kartta bir sinir ağının uçtan uca gecikmesini ve gerçek zamanlı çalışıp çalışmadığını görmek. RNNoise seçilmiş bir model değildir; karşılaştırma amacıyla ölçülür. Ekip bir model seçince aynı ölçüm o modelle tekrarlanır.

Üç gecikme türü (algoritmik, işlem süresi / RTF, uçtan uca), `gecikme_dl_adaylari.md` dosyasındaki sütunlarla aynıdır.

## 2. Beklenen değerler (hesap)

Ölçüm, aşağıdaki hesapları doğrulamak için yapılır. Değerler defterin kodundan ve literatür matrisinden kontrol edildi.

| Yöntem | Algoritmik gecikme (ms) | Not |
|---|---|---|
| Bant geçiren (300–3400 Hz, 6. derece Butterworth) | 0 + 0 = 0; grup gecikmesi 0,3–4 | Bant ortasında ~0,3 ms, 1000 Hz'de ~0,4 ms, 350 Hz'de ~2,8 ms, 300 Hz kenarında ~4 ms |
| Ton modeli (izlemeli çentik, ~25 Hz) | 0 + 0 = 0 | Grup gecikmesi yalnız çentiğin ±25 Hz yakınında 2,5–6 ms (orası zaten siliniyor), konuşmanın kalanında < 1 ms. Canlı sistemde tonları bulmak için ilk ~4 s gerekir (başlangıç süresi, gecikme değil). |
| Klasik zincir (çentik → bant) | ~0,3–4 | Varsayılan donanım payıyla toplam ~4 ms (bant ortası) ile ~7,7 ms (300 Hz kenarı) arası |
| Spektral çıkarma | 20 + 0 = 20 | 20 ms pencere, 10 ms adım; 10 ms sınırını aşıyor, klasik zincirde yok |
| RNNoise | ~30 | Çıkış 20 ms geride (defterde ölçüldü) + 10 ms kare beklemesi. Makalede (L75) yalnız "20 ms pencere, 10 ms adım" var; öngörü yazmıyor. |
| DeepFilterNet3 | 20 + 20 = 40 | Matristeki L50 ile aynı |

## 3. Malzeme

- **Kart:** NVIDIA Jetson Orin Nano Super (8 GB); karşılaştırma için Raspberry Pi 5 (8 GB).
- **Ses arabirimi:** Focusrite Scarlett 4i4 (4. nesil), USB.
- **Kablo:** Kablo ve adaptör setinden, Scarlett'in hat çıkışını (TRS) kendi girişine bağlayan bir kablo.

Scarlett'in yazılımdaki "loopback" özelliği kullanılmaz: o ses dijital olarak geri döner, çeviricilerden (ADC/DAC) geçmez. Ölçüm fiziksel kabloyla yapılır.

## 4. Düzenek

**Bağlantı:** Kart → Scarlett 4i4 (USB) → çıkış ──kablo──→ giriş. Kart kendi çaldığı sesi kaydeder.

**İki ölçüm türü:**

- **İşlemsiz:** Test sesi doğrudan çalınıp geri kaydedilir; kayma yalnız donanım gecikmesidir. Defterdeki kod bunu yapıyor.
- **İşlemli:** Test sesi çalınmadan önce yöntemden (ör. çentik → bant) geçirilir. Defterdeki loopback kodu yalnız işlemsiz ölçümü yapıyor; işlemli ölçüm için bu ekleme yapılacak.
- **Yöntemin payı = işlemli − işlemsiz.**

**Test sesleri:**

- **Tarama sesi (chirp), 300–3400 Hz:** Defterdeki test sesi. Kendini tekrar etmediği için kayma tek anlamlı bulunur.
- **Kenar ve bant ortası tonları:** Grup gecikmesi frekansa bağlı olduğu için tek tarama sesi farkı ortalamaya gömer. Test edilen süzgecin kenarına yakın bir frekans (ör. 350 Hz) ve bant ortası (ör. 1000 Hz) seçilir; beklenen değerler o süzgeç için önceden hesaplanır (Bölüm 2). Süzgeç değişirse (bant sınırı, derece, FIR) bu değerler yeniden hesaplanır.
- Tonlar sürekli değil, **kısa ton patlaması** olarak çalınır (birkaç periyot, başı ve sonu yumuşatılmış). Sürekli ton her periyotta kendini tekrar ettiği için çapraz ilişki yanlış kaymayı seçebilir.

**Ses seviyesi:** Her ölçüm öncesi bir deneme kaydı alınır. Kaydın tepe değeri 0,1–0,8 arasında değilse seviye `alsamixer` ile ya da koddaki genlikle (defterde `0.5 * chirp`) ayarlanır. 1'e yakın tepe kırpma demektir.

## 5. Ölçümler

| Değişken | Değerler | Gerekçe |
|---|---|---|
| Cihaz | Jetson Orin Nano Super, Raspberry Pi 5 | |
| Tampon | 64, 128, 256 örnek (kart iyi çalışırsa 32) | 64 defterin varsayımı; 128 ve 256 yaygın güvenli değerler. Amaç takılmadan inilebilen en küçük tamponu bulmak. Literatür değeri değil, ekip seçimi. |
| Yöntem | İşlemsiz; çentik → bant; RNNoise | |
| Test sesi | Tarama: bütün yöntemlerde. 350 ve 1000 Hz patlamaları: işlemsiz ve çentik → bant | RNNoise frekansa bağlı bir süzgeç değil |
| Tekrar | Başlangıçta 10; sonuçların dağılımına göre artırılır | Sabit bir kural yok; 10, oynamayı görmeye yeten pratik bir başlangıç |

48 kHz'de tampon süreleri:

| Tampon | Bir paket | Giriş + çıkış |
|---|---|---|
| 64 | 1,3 ms | 2,7 ms |
| 128 | 2,7 ms | 5,3 ms |
| 256 | 5,3 ms | 10,7 ms (tek başına 10 ms'yi aşar) |

RNNoise sesi 10 ms'lik (480 örnek) karelerle işler; tampon küçük olsa bile kare dolmadan işlem başlamaz. Beklenen: donanım + ~30 ms.

**İşlem süresi:** Ölçüm sırasında her karenin işlem süresi kaydedilir; ortalama ve en kötü süre, RTF (ortalama işlem ÷ kare süresi, hedef < 0,5) ve süresini aşan kare sayısı (0 olmalı) raporlanır.

Bir cihazda yaklaşık 3 tampon × 7 test × 10 tekrar = 210 ölçüm. Ölçümler betikle otomatik yapılır (~15–20 dk).

## 6. Sonuç tablosu

Her ayar (cihaz + tampon + yöntem + test sesi) için bir satır:

| Sütun | İçerik |
|---|---|
| Cihaz | Jetson Orin Nano Super / Raspberry Pi 5 |
| Tampon | 64 / 128 / 256 |
| Yöntem | İşlemsiz / Çentik → bant / RNNoise |
| Test sesi | Tarama / 350 Hz / 1000 Hz |
| Uçtan uca gecikme (ms) | ortalama, en düşük, en kötü |
| Yöntemin payı (ms) | işlemli − işlemsiz |
| Beklenen (ms) | Bölüm 2'deki hesap (ör. 350 Hz'de ~2,8) |
| İşlem süresi (ms) | ortalama ve en kötü |
| RTF | ortalama işlem ÷ kare süresi (hedef < 0,5) |
| Süresini aşan kare | sayı (0 olmalı) |
| Not | Takılma, çıtırtı, tuhaflık |

"Beklenen" sütunu hesabı doğrulamak için: ölçüm beklenene yakınsa hesap doğru; uzaksa hesapta görmediğimiz bir etken var. En kötü değer ayrıca önemli, çünkü tek bir gecikme sıçraması bile konuşanı rahatsız edebilir.

Her tek ölçüm ayrıca ham veri olarak CSV'ye yazılır. Bu dosyada gerçek kayıt yok, yalnız test sesleri ve sayılar; depoya konabilir.

## 7. Riskler

| Risk | Etkisi | Önlem |
|---|---|---|
| Saf tonla ölçüm | Çapraz ilişki tekrar eden periyotlar arasında yanlış kaymayı seçebilir | Kısa, yumuşatılmış ton patlaması kullanılır |
| Küçük tamponda takılma | Ses kesilir, ölçüm bozulur | Takılma not edilir, o tampon "kullanılamaz" sayılır |
| Kart tam hızda çalışmıyor | Enerji tasarrufu işlem süresini uzatır | Ölçümden önce performans modu açılır (Jetson'da `jetson_clocks`) |
| Scarlett gerçek sistemi temsil etmiyor | Helikopterdeki ses birimlerinin (DACP / DADU) gecikmesi farklı | Sonuçlar prototipin gecikmesi olarak raporlanır, helikopterinki değil |

---

*Beklenen değerler defterin kodundan (`m_bandpass`, `m_tone_notch`, `m_spectral_sub`, `m_rnnoise`) ve LIFT UP literatür matrisinden (L50, L75) kontrol edildi.*
