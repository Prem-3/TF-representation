clear; 
close all; 
clc;

%% Step 1: Create or Load Signal
fs = 1000;                   % Sampling frequency
t = 0:1/fs:1-1/fs;           % 1 second signal

% Multi-component test signal
x = sin(2*pi*50*t) + 0.5*sin(2*pi*120*t) + sin(2*pi*300*t);
x = x + 0.3*randn(size(t));  % Add noise

%% Step 2: TFR Configuration
config.n_fft = 256;
config.window = hamming(config.n_fft);
config.noverlap = config.n_fft/2;

%% Step 3: Choose which transform to compute
method_list = {'stft', 'spectrogram', 'stockwell', 'cwt', 'wvd'};

for i = 1:length(method_list)
    method = method_list{i};

    fprintf('Computing TFR using %s...\n', method);

    [TFR, tt, ff] = compute_tfr(x, fs, method, config);

    %% Step 4: Visualization
    plot_tfr(TFR, tt, ff, method);
end
