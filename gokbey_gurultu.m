function [y, fs, p] = gokbey_gurultu(senaryo, goster)
% GOKBEY_GURULTU  GÖKBEY'e benzeyen sentetik kokpit gürültüsü üretir.
%
%   gokbey_gurultu('ucus')    ileri uçuş, devir %100
%   gokbey_gurultu('yer')     yer çalıştırma, devir ~%70
%   gokbey_gurultu('kayma')   uçuşta devir 10 s içinde %97'den %103'e kayar
%
%   Çıktılar (çalıştığı klasöre yazılır):
%     gokbey_<senaryo>.wav  16 kHz, hattaki gibi 300–3000 Hz'e kısılmış gürültü
%     gokbey_<senaryo>.png  spektrogram ve ortalama spektrum
%
%   Neden sentetik? Gerçek kayıtlarda temiz konuşma yok (P11), bu yüzden
%   bir yöntemin ne kadar iyileştirdiği ölçülemez. Sentetik gürültüyü
%   temiz konuşmayla biz karıştırırsak (karistir.m) STOI hesaplanabilir.
%   Ayrıca her bileşen ayrı açılıp kapatılabilir, gizli veriye de dokunulmaz.
%
%   Bileşenler ve hangi probleme karşılık geldikleri:
%     dişli tonları + rotor modülasyonu   P1 (1. kademe)
%     devirle kayan ton frekansları       P4
%     kuyruk rotoru tonları               P3
%     motor tonları                       P7
%     geniş bant (hava akışı + genel)     P8
%     300–3000 Hz hat bandı               S6 (L67, L81)
%
%   Sayıların dayanağı literatür matrisindeki ID'lerdir. "VARSAYIM" yazan
%   değerler kaynakta yok; GÖKBEY kayıtları ya da danışman bilgisi
%   gelince düzeltilmeli.
%
%   Hiçbir araç kutusu gerekmez (yalnız temel MATLAB). Octave'da da çalışır.

if nargin < 1, senaryo = 'ucus'; end
if nargin < 2, goster = true; end

%% 1) Parametreler -------------------------------------------------------
p.senaryo = senaryo;
p.fs   = 16000;   % örnekleme hızı (Hz); 3 kHz'lik hat bandı için yeterli
p.sure = 10;      % süre (s)

% Devir, nominalin yüzdesi. GÖKBEY sabit devirli: iki motorla uçuşta
% %97–103 (L97). Yerde ~%70 (danışman, 3 Kasım).
switch senaryo
    case 'ucus'
        p.devir_bas = 100; p.devir_son = 100;
        p.hava_akisi_dB = 0;     % ileri uçuşta hava akışı gürültüsü artar (L19)
    case 'yer'
        p.devir_bas = 70;  p.devir_son = 70;
        p.hava_akisi_dB = -15;   % yerde ileri hız yok, hava akışı zayıf; VARSAYIM
    case 'kayma'
        p.devir_bas = 97;  p.devir_son = 103;   % 10 s'de %6 = saniyede %0,6
        p.hava_akisi_dB = 0;     % (L94: geçişler saniyede en fazla ~%1)
    otherwise
        error('Senaryo ''ucus'', ''yer'' ya da ''kayma'' olmali.');
end

% Dişli kenetlenme tonları, %100 devirde (Hz). GÖKBEY'inki yayımlanmamış;
% Black Hawk örneği kullanılıyor (L93): planet dişlisi 980 Hz ve katları
% 1960, 2940 Hz; konik dişli 2012 Hz. Benzer helikopterlerde en düşük
% kenetlenme tonu ~450–980 Hz (L05).
p.disli_f  = [980 1960 2940 2012];
p.disli_dB = [  0   -4   -8   -3];     % birbirine göre seviyeler; VARSAYIM
% Rotor her pal geçişinde dişli tonlarının şiddetini dalgalandırıyor
% (L05: tonlar rotor frekanslarıyla modüle oluyor). Spektrumda tonun
% iki yanında yan bantlar olarak görünür.
p.ana_rotor_bpf = 313.66/60*5;         % 26,1 Hz: 313,66 dev/dk, 5 pal (L96)
p.am_derinlik   = 0.3;                 % VARSAYIM

% Kuyruk rotoru: 1497 dev/dk, 4 pal -> kanat geçişi 99,8 Hz ve katları (L96).
% Temel ton bandın altında; banda yalnız 3. ve üstü harmonikler girer.
p.kuyruk_bpf       = 1497/60*4;
p.kuyruk_harmonik  = 12;               % ~1,2 kHz'e kadar
p.kuyruk_dB        = -10;              % dişli tonuna göre; danışman "en az" dedi; VARSAYIM
p.kuyruk_azalma_dB = 3;                % her harmonikte azalma; VARSAYIM

% Motor tonları (Hz). GÖKBEY'inki bilinmiyor; H120 örneği (L19):
% güç türbini 738 Hz, gaz jeneratörü 902 Hz. Devirle ölçeklenmiyor; VARSAYIM.
p.motor_f  = [738 902];
p.motor_dB = [ -6  -9];                % VARSAYIM

% Geniş bant: hava akışı 150–500 Hz'de yoğun (L19) + genel geniş bant
% (pembe gürültü, frekans arttıkça azalan).
% Tonların toplam gücü ile geniş bandın gücü, hat bandı içinde eşit.
% Bu oranda tonlar spektrumda geniş bandın yaklaşık 10–30 dB üstünde
% görünür (L79); test çıktısında ölçülüyor.
p.ton_gb_oran_dB = 0;                  % VARSAYIM

p.bant       = [300 3000];             % hat bandı (L67, L81)
p.cikis_dBFS = -20;                    % WAV seviyesi; kırpma olmasın diye
p.tohum      = 1;                      % aynı ayarla her seferinde aynı gürültü

%% 2) Zaman ve devir ------------------------------------------------------
fs = p.fs;
N  = round(p.sure*fs);
t  = (0:N-1)'/fs;
rng(p.tohum);
devir = p.devir_bas + (p.devir_son - p.devir_bas)*t/p.sure;   % yüzde
olcek = devir/100;   % tüm devire bağlı frekanslar bu oranla kayar

%% 3) Tonal bileşenler -----------------------------------------------------
% Frekans zamanla değişebildiği için faz, anlık frekansın toplamıyla
% hesaplanır (sin(2*pi*f*t) yalnız sabit frekansta doğru olur).
faz = @(f0) 2*pi*cumsum(f0*olcek)/fs + 2*pi*rand;

rotor_faz = faz(p.ana_rotor_bpf);
am = 1 + p.am_derinlik*cos(rotor_faz);

disli = zeros(N,1);
for k = 1:numel(p.disli_f)
    A = 10^(p.disli_dB(k)/20);
    disli = disli + A*am.*cos(faz(p.disli_f(k)));
end

kuyruk = zeros(N,1);
for h = 1:p.kuyruk_harmonik
    A = 10^((p.kuyruk_dB - (h-1)*p.kuyruk_azalma_dB)/20);
    kuyruk = kuyruk + A*cos(faz(h*p.kuyruk_bpf));
end

motor = zeros(N,1);
for k = 1:numel(p.motor_f)
    A = 10^(p.motor_dB(k)/20);
    motor = motor + A*cos(2*pi*p.motor_f(k)*t + 2*pi*rand);
end

tonal = disli + kuyruk + motor;

%% 4) Geniş bant ------------------------------------------------------------
% Pembe gürültü: beyaz gürültüyü bilinen bir IIR süzgeçten geçirmek.
bp = [0.049922035 -0.095993537 0.050612699 -0.004408786];
ap = [1 -2.494956002 2.017265875 -0.522189400];
pembe = filter(bp, ap, randn(N,1));
pembe = pembe/sqrt(mean(pembe.^2));

% Hava akışı: beyaz gürültüyü 150–500 Hz'e odaklı bant geçirenden geçirmek.
f0 = sqrt(150*500);            % bandın geometrik ortası (~274 Hz)
Q  = f0/(500-150);
w0 = 2*pi*f0/fs; alfa = sin(w0)/(2*Q);
bb = [alfa 0 -alfa]/(1+alfa);
ab = [1+alfa -2*cos(w0) 1-alfa]/(1+alfa);
hava = filter(bb, ab, randn(N,1));
hava = hava/sqrt(mean(hava.^2));

genis = pembe + 10^(p.hava_akisi_dB/20)*hava;

%% 5) Hat bandına kısma ve seviyeleri ayarlama --------------------------------
tonal_b = bant_sinirla(tonal, fs, p.bant);
genis_b = bant_sinirla(genis, fs, p.bant);

% Geniş bandı, tonlarla istenen güç oranını verecek şekilde ölçekle.
Pt = mean(tonal_b.^2);
Pg = mean(genis_b.^2);
genis_b = genis_b*sqrt(Pt/Pg/10^(p.ton_gb_oran_dB/10));

y = tonal_b + genis_b;
y = y/sqrt(mean(y.^2))*10^(p.cikis_dBFS/20);
if max(abs(y)) >= 1
    error('Cikis kirpiliyor; p.cikis_dBFS degerini dusurun.');
end

dosya = ['gokbey_' senaryo];
audiowrite([dosya '.wav'], y, fs);

%% 6) Özet ve çizim ---------------------------------------------------------
fprintf('\n%s: devir %%%g -> %%%g\n', senaryo, p.devir_bas, p.devir_son);
fprintf('  Disli tonu 980 Hz -> %.0f ile %.0f Hz arasinda\n', ...
        980*p.devir_bas/100, 980*p.devir_son/100);
fprintf('  Kuyruk rotoru temel tonu %.1f Hz (bandin altinda)\n', ...
        p.kuyruk_bpf*p.devir_bas/100);
fprintf('  Yazildi: %s.wav\n', dosya);

if goster
    fig = figure;
else
    fig = figure('Visible', 'off');
end
spektrum_ciz(y, fs, senaryo);
print(fig, '-dpng', '-r110', [dosya '.png']);
fprintf('  Yazildi: %s.png\n', dosya);
if ~goster, close(fig); end
end

function spektrum_ciz(y, fs, baslik)
% Spektrogram ve ortalama spektrum; araç kutusu gerektirmez.

% Spektrogram: 32 ms'lik Hann pencereleri, 8 ms kaydırma.
L = 512; H = 128;
w = 0.5 - 0.5*cos(2*pi*(0:L-1)'/(L-1));
nk = floor((numel(y)-L)/H) + 1;
S = zeros(L/2+1, nk);
for k = 1:nk
    F = fft(y((k-1)*H + (1:L)).*w);
    S(:,k) = abs(F(1:L/2+1)).^2;
end
f  = (0:L/2)'*fs/L;
tt = ((0:nk-1)*H + L/2)/fs;

subplot('Position', [0.13 0.63 0.68 0.30]);
SdB = 10*log10(S + eps);
imagesc(tt, f, SdB);
axis xy; ylim([0 4000]);
caxis(max(SdB(:)) + [-70 0]);
xlabel('Zaman (s)'); ylabel('Frekans (Hz)');
title(['Spektrogram: ' baslik]);
colorbar;

% Ortalama spektrum: 256 ms'lik pencereler (3,9 Hz çözünürlük), tonlar
% ile geniş bandın farkı burada okunur.
L2 = 4096; H2 = 2048;
w2 = 0.5 - 0.5*cos(2*pi*(0:L2-1)'/(L2-1));
nk2 = floor((numel(y)-L2)/H2) + 1;
P = zeros(L2/2+1, 1);
for k = 1:nk2
    F = fft(y((k-1)*H2 + (1:L2)).*w2);
    P = P + abs(F(1:L2/2+1)).^2;
end
P = P/nk2;
f2 = (0:L2/2)'*fs/L2;

subplot('Position', [0.13 0.12 0.68 0.32]);
PdB = 10*log10(P + eps);
plot(f2, PdB - max(PdB));
xlim([0 4000]); ylim([-80 5]); grid on;
xlabel('Frekans (Hz)'); ylabel('Seviye (dB, tepe = 0)');
title('Ortalama spektrum');
end
