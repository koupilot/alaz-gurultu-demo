# Derin Öğrenme Adaylarının Gecikme Özeti

> **Özet.** Bu belge, LIFT UP literatür matrisindeki derin öğrenme tabanlı konuşma iyileştirme modellerinin gecikme değerlerini tek tabloda topluyor ve demo defterinde ölçülen değerlerle karşılaştırıyor. Literatürde 10 ms ve altına inen modellerin hiçbiri helikopter benzeri gürültüde denenmemiştir. Helikopter benzeri (İHA, motor, robot) gürültüde denenen modeller ise ya en az 37–40 ms gecikmelidir ya da gerçek zamanlı çalışmamaktadır.

---

## 1. Amaç ve kapsam

Demo defteri yalnız iki derin öğrenme modelini (RNNoise, DeepFilterNet3) ölçüyor. Bu belge, matristeki diğer adayları da ekleyerek şu soruyu cevaplar:

**10 ms ek gecikme sınırına uyan ve bize benzer gürültüde denenmiş bir model var mı?**

**Kapsam:** *4-Yöntemler* sekmesinde ailesi "Derin öğrenme" veya "Hibrit (DSP + DL)" olan model satırları.

**Kapsam dışı:**
- L55, L73, L74: Eğitim yöntemi, model değil.
- L60: Gecikme bilgisi yok, genel gürültüde denenmiş.
- L01, L15, L16: Gürültü kestirimi yapıyor, konuşma iyileştirme modeli değil.

## 2. Tanımlar

| Terim | Anlamı |
|---|---|
| **Algoritmik gecikme** | Yöntemin yapısından gelen, hızlı donanımla da kısalmayan bekleme. *Çerçeve + öngörü* olarak yazıldı. |
| **İşlem süresi / RTF** | Bir çerçevenin hesaplanma süresi ya da gerçek zaman faktörü (RTF < 1 ise gerçek zamana yetişir). Yanında ölçüldüğü donanım var. |
| **Uçtan uca gecikme** | Mikrofondan kulaklığa toplam süre: algoritmik + işlem + ses kartı tamponları. |
| **Bize benzer gürültü** | Tonal ve geniş bantlı bileşenleri birlikte içeren gürültü (İHA, motor, robot). Tablolarda **kalın**. |

Hücrelerde `–` makalede bilgi olmadığını, `?` öngörünün belirtilmediğini, `L` ile başlayan kodlar matristeki kaynak numaralarını gösterir (tam künyeler: Bölüm 6).

## 3. Literatürdeki derin öğrenme adayları

**Tablo 1.** Algoritmik gecikmeye göre sıralı; sayı verilmeyenler en sonda.

| Model (ID) | Denendiği gürültü | Algoritmik gecikme (ms) | İşlem süresi / RTF | Uçtan uca | Kod |
|---|---|---|---|---|---|
| Deep FIR (L69) | Genel (ev) | 1 + 0 = 1; grup gecikmesiyle 1,25 | Adım başına 0,72 ms (HiFi4 DSP) | 3,35 ms | Belirtilmemiş |
| Conv-TasNet (L52) | Gürültü yok (konuşmacı ayırma) | 2 + 0 = 2 | Çerçeve başına 0,4 ms (i7) | – | Var |
| CRUSE, düşük gecikme karşılaştırması (L104) | Genel | 2,5–20 (ayara göre) | 20 ms'de 230 M, 3 ms'de 1,54 G MAC/s | – | Belirtilmemiş |
| Çift pencereli STFT + DNN (L100) | Genel | 4 + 0 = 4; ileri tahminle 2 | Ölçülmemiş | – | Belirtilmemiş |
| Düşük gecikmeli derin filtre (L70) | Genel | 6 + 2 = 8 | Ölçülmemiş | – | Belirtilmemiş |
| RNNoise (L75) | Genel | 20 + ? | x86'da çekirdeğin %1,3'ü, Raspberry Pi 3'te %14'ü | – | Var |
| DTLN (L77) | Genel | 32 + 0 = 32 | 32 ms'lik çerçeve başına 0,65 ms (i5) | – | Var |
| GTCRN (L51) | Genel | 32 + 0 = 32 | Ölçülmemiş (39,6 MMAC/s) | – | Var |
| cMPDR-DNN (L101) | **Elektrikli motor** | 32 + ?; gerçek zamanlı değil | Ölçülmemiş | – | Var |
| DeepFilterNet (L48) | Genel | 20 + 20 = 40 | Ölçülmemiş (0,35 GMAC/s) | – | Var |
| DeepFilterNet2 (L49) | Genel | 20 + 20 = 40 | RTF 0,04 (i5), 0,42 (Raspberry Pi 4) | – | Var + hazır model |
| DeepFilterNet3 (L50) | Genel | 20 + 20 = 40 | RTF 0,19 (i5) | – | Var + hazır model |
| DeepFilterNet3, robot gürültüsüyle eğitilmiş (L103) | **Robot motoru (ton + darbe)** | 20 + 20 = 40 | Ölçülmemiş | – | Var (temel model) |
| PercepNet (L76) | Genel | 10 + 30 = 40 ¹ | Mobil x86 çekirdeğinin %5,2'si (i7) | – | Belirtilmemiş |
| Çoklu gürültü koşulunda DNN (L53) | Genel (ofis) | 16 + 40 = 56 | Ölçülmemiş | – | Yok |
| DCCRN (L78) | Genel | 25 + 37,5 = 62,5 ² | Çerçeve başına 3,12 ms (i5) | – | Belirtilmemiş |
| 12 modelin karşılaştırması (L72) | **İHA** | Belirtilmemiş (gelecek bağlamı 37 ms – tüm sinyal) | GTX 1080 Ti'de ölçülmüş | – | Belirtilmemiş |
| Devirle koşullandırılmış modeller (L58) | **İHA** | Gerçek zamanlı değil (2 sn'lik parçalar) | Hafif sürümün çıkarımı 7,1 ms (dizüstü) | – | Var |
| Edge-BS-RoFormer (L102) | **İHA** | Gerçek zamanlı değil (1 sn'lik parçalar) | RTF 0,325 (Jetson AGX Xavier) | – | Var |
| Önceden eğitilmiş modele adaptör (L54) | **İHA** | Belirtilmemiş | Ölçülmemiş | – | Yok |

¹ Yazarlar toplam gecikmeyi, pencere örtüşmesi dahil 40 ms olarak veriyor.
² Makale yalnız öngörüyü (37,5 ms) veriyor; 62,5 ms toplamı ekibin hesabıdır.

## 4. Demo defteriyle karşılaştırma

**Tablo 2.** Defterde çalıştırılan iki modelin literatür ve defter değerleri.

| Model | Literatürde (matris) | Defterde: algoritmik | Defterde: algoritmik + donanım payı ³ | Not |
|---|---|---|---|---|
| RNNoise (L75) | 20 + ? | ~30 ms: çıkış gecikmesi 20 ms (ölçüldü) + kare beklemesi 10 ms | ~33,7 ms | Gerçek zamanlı çalışmada 10 ms kare beklemesi ekleniyor. Kare başına işlem süresi ortalama 0,66 ms, en kötü 8,05 ms (Colab işlemcisi) ⁴ |
| DeepFilterNet3 (L50) | 20 + 20 = 40 | 40 ms (tasarım değeri, ölçülmedi) | ~43,7 ms | Literatür değeriyle aynı |
| DeepFilterNet3, ileri bakışsız sürüm | Matriste yok | ~20 ms (tasarım değeri) | ~23,7 ms ⁴ | Literatür değeri değil; defterin tahmini |

³ Defter, algoritmik gecikmeye varsayılan bir donanım payı ekliyor: 48 kHz'de 64 örneklik giriş ve çıkış tamponu (2,7 ms) ile ADC/DAC çeviricileri (~1 ms), toplam ~3,7 ms. Gerçek değer, kartta loopback testiyle ölçülecek. İşlem süresi dahil değildir; bu yüzden tanımdaki uçtan uca gecikme değildir.
⁴ Defterde kayıtlı çıktı yok; bu değerler [ALAZ gürültü bastırma demosu ne denedik, ne öğrendik.pdf](./ALAZ%20g%C3%BCr%C3%BClt%C3%BC%20bast%C4%B1rma%20demosu%20ne%20denedik,%20ne%20%C3%B6%C4%9Frendik.pdf) raporunun 9. sayfasından alındı.

## 5. Bulgular

1. **10 ms ve altı:** Bu sınıra inen dört model (L69, L52, L100, L70) ve bir karşılaştırma çalışması (L104) var. Hiçbiri helikopter ya da harmonik gürültüde denenmemiş. L52 ise gürültü bastırmada değil, yalnız konuşmacı ayırmada denenmiş.
2. **Bize benzer gürültü:** Bu gürültülerde denenen modellerin gecikmesi ya en az 37–40 ms (L72, L103) ya da gerçek zamanlı çalışmıyorlar: L58 ve L102 sesi 1–2 sn'lik parçalarla işliyor, L101 gürültüyü kaydın tamamından kestiriyor. L54 gecikme vermiyor.
3. **Gömülü kart:** Gömülü kartta RTF < 0,5 olan modeller var (RNNoise Pi 3'te çekirdeğin %14'ü, DFN2 Pi 4'te RTF 0,42, L102 Jetson'da RTF 0,325), ama hiçbiri 10 ms'ye uymuyor. L69 bir DSP'de çalışıyor ve 10 ms'ye uyuyor, ancak yalnız genel gürültüde denenmiş.
4. **Uçtan uca gecikme:** Literatürde yalnız L69 uçtan uca gecikmeyi ölçmüş (3,35 ms). Diğer modellerde işlem süresi ve donanım payı algoritmik gecikmenin üstüne eklenecek; bu yüzden kesin değer ancak kendi kartımızda ölçülebilir.

**Sonuç:** Hem bize benzer gürültüde denenmiş hem de 10 ms sınırına uyan bir derin öğrenme modeli literatürde bulunmamaktadır. Demo defterinin vardığı sonuç (10 ms'ye yalnız klasik zincir sığıyor) literatürle tutarlıdır.

## 6. Kaynaklar

| ID | Kaynak |
|---|---|
| L48 | Schröter vd. (2022). DeepFilterNet: A low complexity speech enhancement framework for full-band audio based on deep filtering. *ICASSP 2022*. |
| L49 | Schröter vd. (2022). DeepFilterNet2: Towards real-time speech enhancement on embedded devices for full-band audio. *IWAENC 2022*. |
| L50 | Schröter vd. (2023). DeepFilterNet: Perceptually motivated real-time speech enhancement. *Interspeech 2023* (Show & Tell). |
| L51 | Rong vd. (2024). GTCRN: A speech enhancement model requiring ultralow computational resources. *ICASSP 2024*. |
| L52 | Luo, Mesgarani (2019). Conv-TasNet: Surpassing ideal time–frequency magnitude masking for speech separation. *IEEE/ACM TASLP* 27(8). |
| L53 | Kumar, Florencio (2016). Speech enhancement in multiple-noise conditions using deep neural networks. *Interspeech 2016*. |
| L54 | Chen vd. (2024). Monaural speech enhancement on drone via adapter based transfer learning. *IWAENC 2024*. |
| L58 | Gulli vd. (2025). Enhancing drone audition with rotor-conditioned deep models. *EURASIP J. Audio, Speech, and Music Processing*, 2025:35. |
| L69 | Dementyev vd. (2024). Towards sub-millisecond latency real-time speech enhancement models on hearables. *arXiv* (ICASSP 2025'te yayımlandı). |
| L70 | Schröter vd. (2022). Low latency speech enhancement for hearing aids using deep filtering. *IEEE/ACM TASLP* 30. |
| L72 | Mukhutdinov, Alex, Cavallaro, Wang (2023). Deep learning models for single-channel speech enhancement on drones. *IEEE Access* 11. |
| L75 | Valin (2018). A hybrid DSP/deep learning approach to real-time full-band speech enhancement. *IEEE MMSP 2018*. |
| L76 | Valin vd. (2020). A perceptually-motivated approach for low-complexity, real-time enhancement of fullband speech. *Interspeech 2020*. |
| L77 | Westhausen, Meyer (2020). Dual-signal transformation LSTM network for real-time noise suppression. *Interspeech 2020*. |
| L78 | Hu vd. (2020). DCCRN: Deep complex convolution recurrent network for phase-aware speech enhancement. *Interspeech 2020*. |
| L100 | Wang, Wichern, Watanabe, Le Roux (2023). STFT-domain neural speech enhancement with very low algorithmic latency. *IEEE/ACM TASLP* 31. |
| L101 | Bologni, Arrieta Larraza vd. (2026). A two-step approach for speech enhancement in low-SNR scenarios using cyclostationary beamforming and DNNs. *arXiv:2602.12986* (ön baskı). |
| L102 | Liu vd. (2025). Edge-deployed band-split rotary position encoding transformer for ultra-low-signal-to-noise-ratio unmanned aerial vehicle speech enhancement. *Drones* 9(6), 386. |
| L103 | Shin vd. (2026). Real time single channel speech enhancement for quadruped robots under real world ego noise conditions. *J. Acoust. Soc. Korea* 45(5). |
| L104 | Wu, Braun (2025). Ultra-low latency speech enhancement – A comprehensive study. *ICASSP 2025*. |

---

*Değerler: LIFT UP literatür matrisi v2, 4-Yöntemler (14 Aralık 2026'da kontrol edildi). Çelişki olursa matris geçerlidir.*
