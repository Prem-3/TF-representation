% function [cwt_matrix, freq_vector] = cwt_qam(x, fs)
% % CWT for complex QAM signals using Morlet wavelet
% 
% N = length(x);
% t = (0:N-1)/fs;
% 
% % Frequencies for CWT
% f_min = 1;
% f_max = fs/2;
% num_freqs = 256;
% 
% freq_vector = linspace(f_min, f_max, num_freqs);
% cwt_matrix = zeros(num_freqs, N);
% 
% for i = 1:num_freqs
%     f0 = freq_vector(i);
% 
%     % Morlet Wavelet parameters
%     sigma = 6 / (2*pi*f0);
% 
%     % Complex Morlet Wavelet
%     wave = ( exp(1j*2*pi*f0*(t - mean(t))) ...
%         .* exp(-(t - mean(t)).^2 / (2 * sigma^2)) ).';
% 
% 
%     % CWT (keep complex output)
%     cwt_matrix(i,:) = conv(x, conj(wave), 'same').';
% end
% end

function [cwt_matrix, freq_vector] = cwt_qam(x, fs, numFreqs)
% FAST Morlet CWT without Wavelet Toolbox
% x = real or complex signal
% fs = sampling frequency
% numFreqs = number of frequency bins (default 256)

    if nargin < 3
        numFreqs = 256;
    end

    x = x(:).';            % force row vector
    N = length(x);
    t = (0:N-1) / fs;

    % Frequency range
    f_min = 1;
    f_max = fs/2;
    freq_vector = linspace(f_min, f_max, numFreqs);

    % Preallocate
    cwt_matrix = zeros(numFreqs, N);

    % Loop over frequencies
    for i = 1:numFreqs
        f0 = freq_vector(i);

        % Morlet wavelet parameters
        sigma = 6 / (2*pi*f0);
        wave = exp(1j * 2*pi*f0 * (t - mean(t))) .* ...
               exp(-(t - mean(t)).^2 / (2*sigma^2));

        % CWT via convolution
        cwt_matrix(i,:) = ifft( fft(x) .* conj(fft(wave)) );
    end
end
