function ST = stockwell_transform_qam(x, fs)
% x must be column vector
x = x(:);
N = length(x);

% FFT of the signal
X = fft(x);

% Pre-allocate S-transform matrix
% ST = zeros(N/2, N);    % Only positive frequencies
nrows = floor(N/2);
ST = zeros(nrows, N);
n = (0:N-1).';
% Loop over frequencies (k = 1…N/2)
for k = 1:nrows
   
    % Gaussian window width for this frequency
    % if k == 0
    %     sigma = N / sqrt(2);
    % else
        sigma = N / (sqrt(2)*k);
    % end
    
    % Construct Gaussian window in frequency domain
    % n = (0:N-1).';
    % gauss = exp(-(n - 0).^2 / (2*sigma^2));
    gauss = exp(-( (0:N-1).' ).^2 / (2 * sigma^2));
    % Window the spectrum
    windowed = X .* gauss;
    
    % Inverse FFT to get time-localized signal
    st_row = ifft(windowed);
    
    % Assign row
    ST(k, :) = st_row.';   
end
end
