function [cwt_matrix, freq_vector] = cwt_qam(x, fs)
% CWT for complex QAM signals using Morlet wavelet

N = length(x);
t = (0:N-1)/fs;

% Frequencies for CWT
f_min = 1;
f_max = fs/2;
num_freqs = 256;

freq_vector = linspace(f_min, f_max, num_freqs);
cwt_matrix = zeros(num_freqs, N);

for i = 1:num_freqs
    f0 = freq_vector(i);

    % Morlet Wavelet parameters
    sigma = 6 / (2*pi*f0);

    % Complex Morlet Wavelet
    wave = ( exp(1j*2*pi*f0*(t - mean(t))) ...
        .* exp(-(t - mean(t)).^2 / (2 * sigma^2)) ).';


    % CWT (keep complex output)
    cwt_matrix(i,:) = conv(x, conj(wave), 'same').';
end
end
