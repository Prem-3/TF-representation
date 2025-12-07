function ST = stockwell_transform_qam(x, nFreq)

   x = x(:).';
N = length(x);

if nargin < 2
        nFreq = 256;  
end
% FFT of the signal
X = fft(x);


ST = zeros(nFreq, N);
%n = (0:N-1).';
freqIdx = round(linspace(1, floor(N/2), nFreq));

for i = 1:nFreq
     k = freqIdx(i);

        sigma = k/ (2*pi);
        t = (0:N-1) - (N/2);
        G = exp(-(t.^2) / (2 * sigma^2));  

        % Compute filtered FFT
        Gw = fft(G, [], 2);                       
        Sw = ifft(X .* Gw,[],2);                 

        ST(i,:) = Sw;   
 end
end