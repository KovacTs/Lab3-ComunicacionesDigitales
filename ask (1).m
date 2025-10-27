% Script: plot_ask_spectrum_svg.m
% Genera la envolvente g(t) de M-ASK, calcula FFT, muestra Figure 1 (tiempo)
% y Figure 2 (espectro) y guarda ambas figuras como SVG.
clear; close all; clc;

% Parámetros
M = 4;                   % orden M-ASK
Rb = 1000;               % bits/s
Rs = Rb / log2(M);       % símbolos/s
sps = 16;                % muestras por símbolo (oversampling)
Fs = Rs * sps;           % frecuencia de muestreo
Nsym = 128;              % número de símbolos a simular

% Símbolos M-ASK (niveles equiespaciados, media 0)
levels = -(M-1):2:(M-1);
rng(0);                   % reproducibilidad
symbols = levels(randi(length(levels), Nsym, 1));

% Envolvente g(t): upsample + pulso rectangular
ups = zeros(Nsym * sps, 1);
ups(1:sps:end) = symbols;
pulse = ones(sps, 1);           % pulso rectangular de duración Ts
g = conv(ups, pulse);           % envolvente en banda base (real para ASK)
t = (0:length(g)-1)' / Fs;

% FFT y eje de frecuencia
Nfft = 2^nextpow2(length(g) * 8);   % zero-pad para mejor resolución
G = fftshift(fft(g, Nfft));
f = (-Nfft/2:Nfft/2-1) * (Fs / Nfft);
mag_db = 20 * log10(abs(G) + eps);

% Figure 1: Envolvente en tiempo
figure(1); clf;                      % fuerza numero = 1
plot(t, real(g), 'b'); hold on;
plot(t, imag(g), 'r--'); hold off;  % imag(g) será cero para ASK real
xlabel('Tiempo (s)'); ylabel('Amplitud');
title('Envolvente compleja g(t) - Figure 1');
legend('Re\{g(t)\}','Im\{g(t)\}');
grid on;

% Figure 2: Espectro
figure(2); clf;                      % fuerza numero = 2
plot(f, mag_db);
xlim([-3*Rs 3*Rs]);
xlabel('Frecuencia (Hz)'); ylabel('Magnitud (dB)');
title('Espectro G(f) - Figure 2');
grid on;

% --- Exportar a SVG ---
out1 = fullfile(pwd, 'figure1_envolvente.svg');
out2 = fullfile(pwd, 'figure2_espectro.svg');

% Preferir exportgraphics (R2020a+), fallback a print -dsvg
if exist('exportgraphics','file') == 2
    try
        exportgraphics(figure(1), out1, 'ContentType', 'vector');
        fprintf('Exportado: %s\n', out1);
    catch err
        warning('exportgraphics falló para Figure 1: %s', err.message);
    end
    try
        exportgraphics(figure(2), out2, 'ContentType', 'vector');
        fprintf('Exportado: %s\n', out2);
    catch err
        warning('exportgraphics falló para Figure 2: %s', err.message);
    end
else
    try
        print(figure(1), out1, '-dsvg');
        fprintf('Exportado (fallback): %s\n', out1);
    catch err
        warning('print -dsvg falló para Figure 1: %s', err.message);
    end
    try
        print(figure(2), out2, '-dsvg');
        fprintf('Exportado (fallback): %s\n', out2);
    catch err
        warning('print -dsvg falló para Figure 2: %s', err.message);
    end
end
