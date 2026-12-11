function y = bant_sinirla(x, fs, bant)
% BANT_SINIRLA  Sinyali iç haberleşme hattının bandına kısar.
%
%   y = bant_sinirla(x, fs, [300 3000])
%
%   Neden: Pilotun M-87 mikrofonu ve hat yalnız 300–3000 Hz'i geçiriyor
%   (L67, L81). Hattaki sese benzemesi için hem gürültü hem konuşma bu
%   banda kısılır.
%
%   Nasıl: 300 Hz'de yüksek geçiren ve 3000 Hz'de alçak geçiren, her biri
%   4. dereceden Butterworth süzgeç. Her süzgeç iki ikinci dereceden
%   bölümden (biquad) oluşur. Katsayılar "Audio EQ Cookbook"
%   formülleriyle hesaplanır, böylece hiçbir araç kutusu gerekmez;
%   yalnız temel MATLAB'daki filter() kullanılır.

if nargin < 3, bant = [300 3000]; end
Qlar = [0.5412 1.3066];   % 4. derece Butterworth'u veren iki bölümün Q değerleri

y = x;
for Q = Qlar
    [b, a] = biquad('yuksek', bant(1), fs, Q);
    y = filter(b, a, y);
end
for Q = Qlar
    [b, a] = biquad('alcak', bant(2), fs, Q);
    y = filter(b, a, y);
end
end

function [b, a] = biquad(tur, f0, fs, Q)
% İkinci dereceden süzgeç katsayıları (Audio EQ Cookbook).
w0 = 2*pi*f0/fs;
alfa = sin(w0)/(2*Q);
c = cos(w0);
switch tur
    case 'alcak'
        b = [(1-c)/2, 1-c, (1-c)/2];
    case 'yuksek'
        b = [(1+c)/2, -(1+c), (1+c)/2];
    case 'bant'   % tepe kazancı 0 dB olan bant geçiren
        b = [alfa, 0, -alfa];
end
a = [1+alfa, -2*c, 1-alfa];
b = b / a(1);
a = a / a(1);
end
