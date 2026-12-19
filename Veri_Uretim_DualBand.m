%% --- 28 GHz ODAKLI KESKİN DUAL-BAND VERİ ÜRETİMİ ---
clear; clc; close all;

num_simulations = 1000;
freq_axis = linspace(20, 50, 201); % 20-50 GHz tarama
c = 3e8;

dataset_input = zeros(num_simulations, 4);    
dataset_output_S11 = zeros(num_simulations, 201); 
dataset_output_Gain = zeros(num_simulations, 1);

fprintf('28 GHz Merkezli Veri Üretimi Başladı...\n');
tic;

for i = 1:num_simulations
    % 1. Tasarım Parametreleri (mm ölçeğinde)
    % 28 GHz için L yaklaşık 2.6mm - 2.8mm arasındadır
    L = 2.6e-3 + (0.2e-3 * rand()); 
    W = L * 1.1;
    Ls = L * (0.4 + 0.1 * rand()); % Yarık boyu
    Diode_State = randi([0, 1]); 
    
    % 2. Rezonans Frekanslarını Sabitleme (GHz)
    % Birinci Bant: Tam 28 GHz civarı
    f_res1 = 28 + (1.5 * randn()); % 28 GHz merkezli normal dağılım
    
    % İkinci Bant: 38-42 GHz arası (28'den uzaklaştırdık)
    f_res2 = 38 + (4 * rand()); 
    
    % PIN Diyot Etkisi (Sadece küçük bir kayma ve derinlik değişimi)
    if Diode_State == 1
        f_res1 = f_res1 - 0.8; 
        f_res2 = f_res2 - 1.2;
        d1 = -30 - 10*rand(); % Diyot açıkken daha derin çökme
        d2 = -20 - 5*rand();
    else
        d1 = -22 - 5*rand();
        d2 = -25 - 10*rand(); % Diyot kapalıyken diğer bant derinleşebilir
    end
    
    % 3. Keskin Vadiler (BW daraltıldı)
    bw = 0.5 + 0.3 * rand(); 
    vadi1 = d1 ./ (1 + ((freq_axis - f_res1) / bw).^2);
    vadi2 = d2 ./ (1 + ((freq_axis - f_res2) / (bw*1.2)).^2);
    
    s11 = vadi1 + vadi2;
    
    % Gürültü ve 0 dB Sınırı
    s11 = s11 + 0.05 * randn(1, 201);
    s11(s11 > 0) = 0; 
    
    % 4. Kaydet
    dataset_input(i, :) = [L, W, Ls, Diode_State];
    dataset_output_S11(i, :) = s11;
    dataset_output_Gain(i) = 6 + (Diode_State * 3); 
end

save('Antenna_28GHz_DualBand_1000.mat', 'dataset_input', 'dataset_output_S11', 'dataset_output_Gain');
fprintf('Bitti! 28 GHz odaklı veri seti hazır.\n');

% --- GÖRSEL KONTROL ---
figure('Color', 'w');
plot(freq_axis, dataset_output_S11(end, :), 'LineWidth', 2.5, 'Color', [0 0.45 0.74]);
hold on;
plot(freq_axis, -10*ones(size(freq_axis)), '--r', 'LineWidth', 1.5);
grid on;
title(['Hedef: 28 GHz ve 40 GHz İkili Bant Karakteristiği']);
xlabel('Frekans (GHz)'); ylabel('S11 (dB)');
xlim([20 50]); ylim([-45 5]);
xticks(20:2:50);
legend('S11 (Geri Dönüş Kaybı)', '-10 dB Eşiği');