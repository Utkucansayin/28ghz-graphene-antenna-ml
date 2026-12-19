%% --- ADIM 2: KONUM TABANLI FAZ KONTROLÜ (DNN) ---
clear; clc; close all;

% 1. GAN Tarafından Üretilen 10.000 Veriyi Yükle
load('Antenna_DualBand_10000_Synthetic.mat');

% Eğitim için Sentetik Konum Verisi Oluşturma (Girdi: Açı)
numSamples = size(synth_L, 1);
theta_input = -90 + 180*rand(numSamples, 1); % -90 ile +90 derece arası rastgele kullanıcı konumu

% Hedef Faz Değerlerini Hesaplama (Etiket: Phase)
% Phased Array Teorisi: phi = (2 * pi * d / lambda) * sin(theta)
d_lambda = 0.5; % Elemanlar arası mesafe oranı
phase_output = rad2deg(2 * pi * d_lambda * sin(deg2rad(theta_input))); 

% 2. DNN Mimarisini Tasarla
layers = [
    featureInputLayer(1, 'Name', 'Konum_Input') % Girdi: Kullanıcı Açısı
    fullyConnectedLayer(128)
    reluLayer
    fullyConnectedLayer(64)
    reluLayer
    fullyConnectedLayer(1, 'Name', 'Faz_Output') % Çıktı: Gereken Faz Kayması
    regressionLayer
];

% 3. Eğitim Ayarları
options = trainingOptions('adam', ...
    'MaxEpochs', 150, ...
    'MiniBatchSize', 256, ...
    'InitialLearnRate', 0.001, ...
    'Plots', 'training-progress', ...
    'Verbose', false);

% 4. Modeli Eğit
fprintf('2. Adım: Konum-Faz İlişkisi Öğreniliyor...\n');
net_phase = trainNetwork(theta_input, phase_output, layers, options);

% 5. TEST: Bir Kullanıcı Konumu İçin Faz Tahmini Yap
test_angle = 30; % Örneğin kullanıcı 30 derecede
predicted_phase = predict(net_phase, test_angle);
fprintf('\nTEST SONUCU:\nKullanıcı Açısı: %d derece\nTahmin Edilen Faz: %.2f derece\n', test_angle, predicted_phase);

save('Phase_Control_Model.mat', 'net_phase');