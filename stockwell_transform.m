function ST = stockwell_transform(x)


N = length(x);
X = fft(x);

ST = zeros(N, N);

for f = 1:N
    % Frequency index
    k = f - 1;

    % Gaussian window width
    if k == 0
        sigma = 1;  % avoid division by zero
    else
        sigma = N / (2 * k);
    end

    % Build Gaussian window
    n = 0:N-1;
    gaussian = exp(-(n - N/2).^2 / (2 * sigma^2));

    % Modulate Gaussian with FFT of signal
    windowed = ifft(gaussian .* circshift(X, [0 -k]));

    % Save the f-th row
    ST(f, :) = windowed;
end

end
