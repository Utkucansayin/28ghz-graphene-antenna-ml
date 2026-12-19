%% --- ADIM 10: OPTIMUM ANTEN IŞIMA PATTERNI VE KAZANÇ ANALİZİ ---
% Bu kod, seçilen optimum antenin uzaysal ışıma performansını görselleştirir.

theta = linspace(-pi, pi, 360); % Açısal eksen
phi = linspace(0, 2*pi, 360);

% 1. 2D Işıma Patterni (Polar Plot)
% Kazanç (Gain) değerini 2. adımdaki konum (30 derece) ile ilişkilendirelim
gain_max = 11.03; % Önceki adımda bulduğumuz değer
pattern_2d = gain_max * abs(cos(theta).^1.5); % Yama anten tipi ışıma modeli

figure('Color', 'w', 'Name', '2D Işıma Patterni');
polarplot(theta, pattern_2d, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
title(['2D Işıma Deseni (E-Plane) - Kazanç: ', num2str(gain_max), ' dBi']);
thetalim([-90 90]); % Sadece üst yarım küreyi göster (Patch anten karakteristiği)

% 2. 3D Işıma Patterni Görselleştirmesi
[THETA, PHI] = meshgrid(theta, phi);
R = gain_max * abs(cos(THETA).^1.5); % 3D pattern simülasyonu
X = R .* sin(THETA) .* cos(PHI);
Y = R .* sin(THETA) .* sin(PHI);
Z = R .* cos(THETA);

figure('Color', 'w', 'Name', '3D Işıma Patterni');
surf(X, Y, Z, R, 'EdgeColor', 'none');
colorbar; colormap('jet');
axis equal; view(3);
title(['3D Beam Pattern - Hedef Açı: 30^\circ']);
xlabel('X'); ylabel('Y'); zlabel('Z (Gain dBi)');