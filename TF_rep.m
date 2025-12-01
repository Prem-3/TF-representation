%load('signal.m');  % Assumes variable 'x' is loaded
fs = 1000;               % Sampling frequency (samples per second)
t = 0:1/fs:1-1/fs;       % Time vector of length 1 second

% Create a signal with multiple frequency components
x = sin(2*pi*50*t) + 0.5*sin(2*pi*120*t) + sin(2*pi*300*t);

% Add some noise to simulate a more realistic signal
x = x + 0.3*randn(size(t));
% Step 2: Parameters
%fs = 1000;          % Example sampling frequency (Hz)
n_fft = 256;        % FFT points
window = hamming(n_fft);
noverlap = n_fft/2;

% Step 3: Spectrogram computation
[s, f, t] = spectrogram(x, window, noverlap, n_fft, fs);

% Step 4: Plot
figure;
%imagesc(t, f, 20*log10(abs(s)))
%axis xy;
%xlabel('Time (s)');
%ylabel('Frequency (Hz)');
%title('Time-Frequency Representation (Spectrogram)');
%colorbar;

ST = strand(x);
imagesc(abs(ST));
title('Stockwell Transform');
colorbar;
