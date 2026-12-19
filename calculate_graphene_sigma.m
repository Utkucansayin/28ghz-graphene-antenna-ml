% Burada kubo formülü ile grafen değeri hesaplanacak
% 3. adımda Reinforcement Learningte kullanılacak olan Fermi enerjisi hesaplanıp girdi olarak alınacak

function [sigma] = calculate_graphene_sigma(Ef, f)

% Ef : Fermi Enerji Seviyesi (eV)
% f: Frekans (Hz)

% Sabitler

e = 1.602e-19; % elektron yükü
hbar = 1.054e-34; % indirgenmiş Planck sabiti
kb = 1.38e-23; % Boltzman Sabiti
T = 300; % Sıcaklık (Kelvin)
tau = 1e-13; % Gevşeme Süresi (6G/THz e göre)
omega = 2*pi*f;

% Kubo Formülü - Intraband (THz frekansları için baskın kısım)
% Bu Formül ile grafenin iletkenliğini hesaplıyorum

numerator = (e^2 * kb * T) / (pi * hbar^2);
term1 = Ef /(kb *T);
term2 = 2 * log(exp(-Ef / (kb * T)) + 1);

sigma_intraband = -1i * numerator * (term1 + term2) / (omega + 1i/tau);

% Toplam iletkenlik ( Intraband THz 'de genellikle ihmal edilir)

sigma = sigma_intraband;

end
