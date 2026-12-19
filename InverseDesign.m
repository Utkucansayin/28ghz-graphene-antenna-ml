%% --- ADIM 4: TERSİNE TASARIM VE OTOMATİK GEOMETRİ ÜRETİMİ ---
clear; clc; close all;

% 1. GAN Tarafından Üretilen Verileri Yükle
if exist('Antenna_DualBand_10000_Synthetic.mat', 'file')
    load('Antenna_DualBand_10000_Synthetic.mat');
else
    error('Hata: Önce GAN kodunu çalıştırıp 10.000 veriyi üretmelisin!');
end

% Giriş (Performans Hedefleri): Kazanç ve Diyot Durumu
X_input = [synth_Gain, synth_Diode]; 

% Çıktı (Tahmin Edilecek Boyutlar): L, W, Ls
Y_output = [synth_L, synth_W, synth_Ls];

% 2. Inverse DNN (Tersine Sinir Ağı) Mimarisini Oluştur
layers = [
    featureInputLayer(2, 'Name', 'Giris_Performans')
    fullyConnectedLayer(128); reluLayer
    fullyConnectedLayer(128); reluLayer
    fullyConnectedLayer(64); reluLayer
    fullyConnectedLayer(3, 'Name', 'Cikti_Boyutlar')
    regressionLayer
];

% 3. Modeli Eğit (Performans -> Boyut İlişkisini Öğrenir)
options = trainingOptions('adam', ...
    'MaxEpochs', 150, ...
    'InitialLearnRate', 0.001, ...
    'Plots', 'training-progress', ...
    'Verbose', false);

fprintf('Tersine Tasarım Modeli Eğitiliyor...\n');
net_design = trainNetwork(X_input, Y_output, layers, options);

%% --- TEST VE GÖRSELLEŞTİRME ---

% 4. Hedef Belirle (Örn: 11 dBi Kazanç ve Aktif Diyot)
hedef_gain = 11.03; 
hedef_diode = 1; 

% Yapay Zeka Boyutları Tahmin Ediyor
tahmin_boyutlar = predict(net_design, [hedef_gain, hedef_diode]);

% Değişkenleri Tanımla (Yazım hatası düzeltildi: tahmin_boyutlar)
L_patch = tahmin_boyutlar(1); 
W_patch = tahmin_boyutlar(2); 
Ls_slot = tahmin_boyutlar(3); 

fprintf('\n=== YAPAY ZEKA TASARIM SONUÇLARI ===\n');
fprintf('Tahmin Edilen L (Uzunluk): %.4f mm\n', L_patch * 1000);
fprintf('Tahmin Edilen W (Genişlik): %.4f mm\n', W_patch * 1000);
fprintf('Tahmin Edilen Ls (Slot): %.4f mm\n', Ls_slot * 1000);

% 5. Teknik Çizimi Gerçekleştir
figure('Color', 'w', 'Name', 'AI Anten Tasarımı');
hold on; axis equal; grid on;

% Yama (Patch) Çizimi
rectangle('Position', [-W_patch/2, -L_patch/2, W_patch, L_patch], ...
          'FaceColor', [0.85 0.5 0.2], 'LineWidth', 1.5);

% U-Slot Geometrisi (Detaylı Slot Çizimi)
slot_w = W_patch * 0.4; % Slot genişliği oranı
slot_t = L_patch * 0.05; % Slot kalınlığı oranı

% Slot bacakları (Beyaz alanlar)
rectangle('Position', [-slot_w/2, -Ls_slot/2, slot_t, Ls_slot], 'FaceColor', 'w'); % Sol
rectangle('Position', [slot_w/2-slot_t, -Ls_slot/2, slot_t, Ls_slot], 'FaceColor', 'w'); % Sağ
rectangle('Position', [-slot_w/2, -Ls_slot/2, slot_w, slot_t], 'FaceColor', 'w'); % Alt köprü

% Başlık ve Etiketler
title(['AI Önerisi: U-Slot Anten (Gain: ', num2str(hedef_gain), ' dBi)']);
xlabel('Genişlik (m)'); ylabel('Uzunluk (m)');

% Boyut Okları (Sembolik)
text(W_patch/2, 0, [' L=', num2str(L_patch*1000, 3), 'mm'], 'Color', 'r', 'FontWeight', 'bold');
text(0, L_patch/2 + 0.0002, ['W=', num2str(W_patch*1000, 3), 'mm'], 'Color', 'b', 'FontWeight', 'bold');