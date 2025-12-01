function [cwt_matrix, freq_vector] = cwt_custom(x, fs)
% Continuous Wavelet Transform (CWT) without MATLAB Toolbox
% Uses Morlet Wavelet
%
% x   : input signal
% fs  : sampling frequency

N = length(x);
t = (0:N-1)/fs;

% Morlet wavelet parameters
f_min = 1;
f_max = fs/2;
num_freqs = 256;        

freq_vector = linspace(f_min, f_max, num_freqs);
cwt_matrix = zeros(num_freqs, N);

for i = 1:num_freqs
    f0 = freq_vector(i);

    % Morlet wavelet definition
    sigma = 6 / (2*pi*f0);
    wave = exp(1j*2*pi*f0*(t - mean(t))) .* exp(-(t - mean(t)).^2 / (2 * sigma^2));

    % Convolution
    cwt_matrix(i,:) = abs(conv(x, conj(wave), 'same'));
end

end
