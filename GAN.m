%% --- ADIM 1.2: GAN ILE VERI ARTIRIMI (1000 -> 10.000) ---
clear; clc; close all;

% 1. Elindeki 1000 Veriyi Yukle
if exist('Antenna_28GHz_DualBand_1000.mat', 'file')
    load('Antenna_28GHz_DualBand_1000.mat');
else
    error('Once veri uretim kodunu calistirip MAT dosyasini olusturmalisin!');
end

% Verileri birleştir: [L, W, Ls, Diode_State, Gain]
realData = [dataset_input, dataset_output_Gain];
[numSamples, numFeatures] = size(realData);

% Normalizasyon (AI icin 0-1 arasi sart)
dataMin = min(realData); dataMax = max(realData);
realDataNorm = (realData - dataMin) ./ (dataMax - dataMin);

% 2. GAN Parametreleri
latentDim = 15; % Gurultu boyutu
numEpochs = 1000; % Masaustunde yaklasik 2-3 dakika surer
miniBatchSize = 64;
learnRate = 0.0002;

% --- AĞ YAPILARI ---
% Generator (Üretici)
genLayers = [
    featureInputLayer(latentDim)
    fullyConnectedLayer(128); reluLayer
    fullyConnectedLayer(64); reluLayer
    fullyConnectedLayer(numFeatures); sigmoidLayer 
];
netG = dlnetwork(layerGraph(genLayers));

% Discriminator (Ayırt Edici)
disLayers = [
    featureInputLayer(numFeatures)
    fullyConnectedLayer(64); leakyReluLayer(0.2)
    fullyConnectedLayer(32); fullyConnectedLayer(1); sigmoidLayer
];
netD = dlnetwork(layerGraph(disLayers));

% --- EGITIM DONGUSU ---
trailingAvgG = []; trailingAvgSqG = [];
trailingAvgD = []; trailingAvgSqD = [];

fprintf('GAN egitiliyor, lutfen bekleyin...\n');

for epoch = 1:numEpochs
    idx = randperm(numSamples);
    for i = 1:floor(numSamples/miniBatchSize)
        batchIdx = idx((i-1)*miniBatchSize+1 : i*miniBatchSize);
        XReal = dlarray(realDataNorm(batchIdx, :)', 'CB');
        Z = dlarray(randn(latentDim, miniBatchSize), 'CB');
        
        % Gradyan hesaplama fonksiyonunu cagir
        [lossG, lossD, gradG, gradD] = dlfeval(@modelGradients, netG, netD, XReal, Z);
        
        % Adam guncelleme
        [netD, trailingAvgD, trailingAvgSqD] = adamupdate(netD, gradD, ...
            trailingAvgD, trailingAvgSqD, epoch, learnRate);
        [netG, trailingAvgG, trailingAvgSqG] = adamupdate(netG, gradG, ...
            trailingAvgG, trailingAvgSqG, epoch, learnRate);
    end
    if mod(epoch, 200) == 0
        fprintf('Epoch %d / %d tamamlandi.\n', epoch, numEpochs);
    end
end

% 3. 10.000 YENI TASARIM ÜRETME
ZNew = dlarray(randn(latentDim, 10000), 'CB');
XGenNorm = predict(netG, ZNew);
XGen = (extractdata(XGenNorm)' .* (dataMax - dataMin)) + dataMin;

% Degiskenleri ayir
synth_L = XGen(:, 1); synth_W = XGen(:, 2); 
synth_Ls = XGen(:, 3); synth_Diode = round(XGen(:, 4));
synth_Gain = XGen(:, 5);

% Final Veri Setini Kaydet
save('Antenna_DualBand_10000_Synthetic.mat', 'synth_L', 'synth_W', 'synth_Ls', 'synth_Diode', 'synth_Gain');
disp('ISLEM TAMAM: 10.000 adet yapay zeka uretimi anten verisi kaydedildi.');

% --- Gradyan Fonksiyonu (Script sonuna ekle) ---
function [lossG, lossD, gradG, gradD] = modelGradients(netG, netD, XReal, Z)
    XGen = forward(netG, Z);
    probReal = forward(netD, XReal);
    probGen = forward(netD, XGen);
    lossD = -mean(log(probReal + 1e-8) + log(1 - probGen + 1e-8));
    lossG = -mean(log(probGen + 1e-8));
    gradG = dlgradient(lossG, netG.Learnables);
    gradD = dlgradient(lossD, netD.Learnables);
end