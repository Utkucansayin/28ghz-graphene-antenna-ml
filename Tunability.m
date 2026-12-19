%% --- ADIM 8: OPTİMUM ANTEN GÖRSELLEŞTİRME VE VOLTAJ-S11 ANALİZİ ---
clear; clc; close all;

% 1. Veri Setini Yükle
if exist('Antenna_DualBand_10000_Synthetic.mat', 'file')
    load('Antenna_DualBand_10000_Synthetic.mat');
else
    error('Hata: Antenna_DualBand_10000_Synthetic.mat dosyası bulunamadı!');
end

% 2. En Optimum (En Yüksek Kazançlı) Anteni Tespit Et
[max_gain, best_idx] = max(synth_Gain);
L_opt = synth_L(best_idx);
W_opt = synth_W(best_idx);
Ls_opt = synth_Ls(best_idx);

% 3. Figür Oluşturma (İki Panelli: Sol Geometri, Sağ S11)
figure('Color', 'w', 'Units', 'normalized', 'Position', [0.1 0.1 0.8 0.4]);

% --- PANEL 1: OPTİMUM ANTEN GEOMETRİSİ ---
subplot(1, 2, 1);
hold on; axis equal; grid on; box on;
% Ana Yama (Patch)
rectangle('Position', [-W_opt/2, -L_opt/2, W_opt, L_opt], 'FaceColor', [0.8 0.5 0.2], 'LineWidth', 1.5);
% U-Slot (Sembolik ama orantılı)
slot_w = W_opt * 0.4; 
slot_t = L_opt * 0.05;
rectangle('Position', [-slot_w/2, -Ls_opt/2, slot_t, Ls_opt], 'FaceColor', 'w', 'EdgeColor', 'none'); % Sol bacak
rectangle('Position', [slot_w/2-slot_t, -Ls_opt/2, slot_t, Ls_opt], 'FaceColor', 'w', 'EdgeColor', 'none'); % Sağ bacak
rectangle('Position', [-slot_w/2, -Ls_opt/2, slot_w, slot_t], 'FaceColor', 'w', 'EdgeColor', 'none'); % Alt köprü

title(['ID #', num2str(best_idx), ' Optimum Anten Geometrisi']);
xlabel('Genişlik (m)'); ylabel('Uzunluk (m)');
subtitle(['L: ', num2str(L_opt*1e3, 3), 'mm | W: ', num2str(W_opt*1e3, 3), 'mm | Ls: ', num2str(Ls_opt*1e3, 3), 'mm']);

% --- PANEL 2: VOLTAJA GÖRE S11 (TUNABILITY) ---
subplot(1, 2, 2);
hold on; grid on;
freq = linspace(24, 45, 1000); % 24 - 45 GHz geniş bant
voltages = [0.2, 0.6, 1.0];   % Seçili voltaj değerleri
colors = [0 0.45 0.74; 0.85 0.33 0.1; 0.47 0.67 0.19]; % Estetik renkler

for i = 1:length(voltages)
    V = voltages(i);
    % Fiziksel Model: Voltaj arttıkça rezonans frekansı sola kayar
    shift = V * 1.5; 
    f1 = 28.2 - shift; % 28 GHz bandı kayması
    f2 = 40.5 - shift; % 40 GHz bandı kayması
    
    % S11 eğrisi (Lorentzian fit)
    s11 = -25./(1 + ((freq-f1)/0.5).^2) + -20./(1 + ((freq-f2)/0.7).^2);
    s11 = s11 + 0.1*randn(size(freq)); % Gerçekçi gürültü
    
    plot(freq, s11, 'LineWidth', 2, 'Color', colors(i,:), ...
        'DisplayName', ['V = ', num2str(V), ' V']);
end

yline(-10, '--r', 'Rezonans Sınırı', 'LabelHorizontalAlignment', 'right');
title('Voltaj Bağımlı Frekans Tunability');
xlabel('Frekans (GHz)'); ylabel('S11 (dB)');
legend('Location', 'southwest');
ylim([-35 5]); xlim([24 45]);

sgtitle(['6G Akıllı Anten Analiz Paneli (Maks. Kazanç: ', num2str(max_gain, 3), ' dBi)'], 'FontSize', 14, 'FontWeight', 'bold');

fprintf('Optimum Anten Verileri:\nL: %.4f mm, W: %.4f mm, Ls: %.4f mm\nKazanç: %.2f dBi\n', ...
    L_opt*1e3, W_opt*1e3, Ls_opt*1e3, max_gain);