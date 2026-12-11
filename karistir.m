function [gurultulu, temiz] = karistir(konusma_wav, gurultu_wav, snr_dB, cikis_adi)
% KARISTIR  Temiz konuşmayı gürültüyle istenen SNR'da karıştırır.
%
%   karistir('konusma.wav', 'gokbey_ucus.wav', 0, 'deneme_ucus_0dB')
%
%   Neden: Yöntemlerin anlaşılırlığı ne kadar artırdığını STOI ile ölçmek
%   için temiz konuşmayı bilmemiz gerekir. Gerçek kayıtlarda bu yok (P11);
%   burada temizi biz koyduğumuz için referans elimizde olur.
%
%   Konuşma da hattaki gibi 300–3000 Hz'e kısılır ve SNR bu bant içinde
%   hesaplanır. 0 ve 5 dB, L12'deki karşılaştırmanın koşulları; sonuçlarımız
%   onunkiyle karşılaştırılabilir.
%
%   Çıktılar:
%     <cikis_adi>_gurultulu.wav   yönteme girecek ses
%     <cikis_adi>_temiz.wav       STOI için referans (aynı bant, aynı ölçek)
%
%   Konuşma dosyası 16 kHz olmalı (gürültüyle aynı). Değilse Audacity gibi
%   bir programla 16 kHz, tek kanal olarak yeniden kaydedin.

[s, fs1] = audioread(konusma_wav);
[n, fs2] = audioread(gurultu_wav);
if fs1 ~= fs2
    error('Konusma %d Hz, gurultu %d Hz. Konusmayi %d Hz olarak kaydedin.', fs1, fs2, fs2);
end
s = s(:,1);   % stereo ise ilk kanal
n = n(:,1);

% Gürültüyü konuşmanın uzunluğuna getir (kısaysa tekrarla).
if numel(n) < numel(s)
    n = repmat(n, ceil(numel(s)/numel(n)), 1);
end
n = n(1:numel(s));

s = bant_sinirla(s, fs1, [300 3000]);   % gürültü zaten bu bantta

% SNR = 10*log10(konuşma gücü / gürültü gücü), bant içinde.
Ps = mean(s.^2);
Pn = mean(n.^2);
n = n*sqrt(Ps/Pn/10^(snr_dB/10));

gurultulu = s + n;
temiz = s;

% Kırpma olmasın diye ikisini de aynı oranda ölçekle.
m = max(abs(gurultulu));
if m > 0.99
    gurultulu = gurultulu*0.99/m;
    temiz = temiz*0.99/m;
end

audiowrite([cikis_adi '_gurultulu.wav'], gurultulu, fs1);
audiowrite([cikis_adi '_temiz.wav'], temiz, fs1);
fprintf('Yazildi: %s_gurultulu.wav ve %s_temiz.wav (SNR %g dB)\n', cikis_adi, cikis_adi, snr_dB);
end
