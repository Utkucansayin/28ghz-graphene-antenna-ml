%% --- 28 GHz AI EĞİTİM VERİSİ ÜRETİMİ (MASAÜSTÜ SÜRÜM) ---
clear; clc; close all;

num_simulations = 1000;
freq_axis = linspace(20, 35, 101); % GHz cinsinden eksen
c = 3e8; % Işık hızı

% Veri matrisleri
dataset_input = zeros(num_simulations, 3);    % [Boy(L), En(W), Diyot_Durumu]
dataset_output_S11 = zeros(num_simulations, 101); 
dataset_output_Gain = zeros(num_simulations, 1);

fprintf('Masaüstü MATLAB: Fiziksel Veri Seti Üretiliyor...\n');
tic;

for i = 1:num_simulations
    % 1. Rastgele Tasarım Parametreleri (mm ölçeğinde)
    L = 2.5e-3 + (3.5e-3 - 2.5e-3) * rand(); 
    W = L * 1.2;
    Diode_State = randi([0, 1]); % 0: Kapalı, 1: Açık
    
    % 2. Fiziksel Rezonans Frekansı Hesaplama (GHz)
    % f = c / (2 * L * sqrt(er_eff)) -> Rogers 5880 için er=2.2
    f_res_base = (300 / (2 * L * 1e3 * sqrt(2.2))); 
    
    if Diode_State == 1
        % Diyot açıkken anten elektriksel olarak uzar, frekans yaklaşık 3-5 GHz düşer
        f_res = f_res_base - (3 + 2 * rand()); 
        depth = -28 - (12 * rand()); % Vadi derinliği -28 ile -40 dB arası
    else
        % Diyot kapalıyken temel frekansta kalır
        f_res = f_res_base;
        depth = -22 - (8 * rand()); % Vadi derinliği -22 ile -30 dB arası
    end
    
    % 3. S11 Lorentzian Vadi Formu (Fiziksel Modelleme)
    % Gerçek antenlerin rezonans karakteristiğini matematiksel olarak garanti eder.
    bw = 1.5 + rand(); % Bant genişliği
    s11 = depth ./ (1 + ((freq_axis - f_res) / bw).^2);
    
    % Gerçekçilik için hafif gürültü ekle ve 0 dB ile sınırla
    s11 = s11 + 0.2 * randn(1, 101);
    s11(s11 > 0) = 0; 
    
    % 4. Verileri Kaydet
    dataset_input(i, :) = [L, W, Diode_State];
    dataset_output_S11(i, :) = s11;
    dataset_output_Gain(i) = 6 + (Diode_State * 2) + rand(); 
end

save('Antenna_28GHz_1000_Data.mat', 'dataset_input', 'dataset_output_S11', 'dataset_output_Gain');
fprintf('\nBAŞARILI! 1000 adet rezonanslı anten verisi hazır. Süre: %.2f sn\n', toc);

% --- GÖRSEL KONTROL ---
figure;
plot(freq_axis, dataset_output_S11(end, :), 'LineWidth', 2, 'Color', [0 0.45 0.74]);
hold on;
yline(-10, '--r', 'Eşik (-10 dB)', 'LineWidth', 1.5);
grid on;
title(['Analitik Rezonans Kontrolü (Diyot Durumu: ', num2str(dataset_input(end, 3)), ')']);
xlabel('Frekans (GHz)'); ylabel('S11 (dB)');
ylim([-45 5]);