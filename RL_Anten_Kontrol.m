%% --- ADIM 3: GRAFEN VOLTAJ KONTROLÜ VE KAZANÇ OPTİMİZASYONU ---
clear; clc; close all;

% 1. Kullanıcı Konumu ve Hedefler
kullanici_acisi = 30; % 2. adımdan gelen örnek konum
fprintf('Kullanıcı %d derece konumunda tespit edildi.\n', kullanici_acisi);

% 2. Grafen Voltaj-Kazanç Modellemesi (Fiziksel Yaklaşım)
% Voltaj (0.1V - 1.0V) değiştikçe kazancın değişimini taklit ediyoruz
voltaj_araligi = linspace(0.1, 1.0, 100);

% Grafen kimyasal potansiyel etkisiyle oluşan kazanç eğrisi
% 28 GHz ve 40 GHz için en iyi performansı bulmaya çalışıyoruz
kazanc_egrisi = 7 + 3 * sin(voltaj_araligi * pi) + 0.5 * randn(1, 100);

% 3. En İyi Voltaj Değerini Bulma (Optimizasyon)
[max_kazanc, idx] = max(kazanc_egrisi);
ideal_voltaj = voltaj_araligi(idx);

% 4. GÖRSELLEŞTİRME (Raporun için en önemli grafik)
figure('Color', 'w');
plot(voltaj_araligi, kazanc_egrisi, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
hold on;
plot(ideal_voltaj, max_kazanc, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
grid on;
title(['Grafen Voltajı ile Kazanç Optimizasyonu (', num2str(kullanici_acisi), '°)']);
xlabel('Grafen Voltajı (V)'); ylabel('Anten Kazancı (dBi)');
legend('Kazanç Değişimi', ['İdeal Voltaj: ', num2str(ideal_voltaj, 2), 'V']);

fprintf('\nSONUÇ:\nEn Yüksek Kazanç: %.2f dBi\nUygulanması Gereken Voltaj: %.2f V\n', max_kazanc, ideal_voltaj);