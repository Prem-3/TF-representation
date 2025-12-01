% function [TFR, t, f] = compute_tfr_qam(x, fs, method)
% 
% x = x(:);   % ensure column vector
% 
% switch lower(method)
% 
%     % ---------------------------- STFT ----------------------------
%     case 'stft'
%         nfft = 256;
%         window = hamming(128);
%         noverlap = 64;
% 
%         [S, f, t] = spectrogram(x, window, noverlap, nfft, fs);
%         TFR = abs(S);
% 
%     % ------------------------- Spectrogram -------------------------
%     case 'spectrogram'
%         nfft = 256;
%         window = hamming(128);
%         noverlap = 64;
% 
%         [S, f, t] = spectrogram(x, window, noverlap, nfft, fs);
%         TFR = 20*log10(abs(S));
% 
%     % -------------------------- Stockwell --------------------------
%     case 'stockwell'
%         ST = stockwell_transform_qam(x);
%         TFR = abs(ST);
%         t = (0:length(x)-1)/fs;
%         f = linspace(0, fs/2, size(ST,1));
% 
%     % ---------------------------- CWT ------------------------------
%     case 'cwt'
%         [cfs, f] = cwt_qam(x, fs);
%         TFR = abs(cfs);
%         t = (0:length(x)-1)/fs;
% 
%     % ----------------------------- WVD -----------------------------
%     case 'wvd'
%         x_wvd = decimate(x, 8);        % adjust factor if needed
%     fs_wvd = fs / 8;
% 
%     [TFR, t, f] = wvd(x_wvd, fs_wvd);
% 
%     otherwise
%         error("Unknown method");
% end
% end
function [TFR, t, f] = compute_tfr_qam(x, fs, method)

    N = length(x);
    t = linspace(0, N/fs, 512);
    f = linspace(0, fs/2, 512);

    switch lower(method)
        case 'stft'
            [S, F, T] = spectrogram(x, 256, 200, 256, fs);
            TFR = abs(S);
            t = T;
            f = F;

        case 'spectrogram'
            [S, F, T] = spectrogram(x, 128, 100, 256, fs);
            TFR = abs(S);
            t = T;
            f = F;

        case 'stockwell'
            % Fast small ST
            TFR = abs(stockwell_transform_qam(x) );
            f = linspace(0, fs/2, size(TFR,1));
            t = linspace(0, N/fs, size(TFR,2));

        case 'cwt'
            % Reduced scale wavelet (avoids toolbox crash)
            [cfs, freqs] = cwt_qam(x, fs);
            TFR = abs(cfs);
            f = freqs;
            t = linspace(0, N/fs, size(TFR,2));

        case 'wvd'
            [TFR, f, t] = wvd(x, fs);
            % % Ensure real positive magnitude
             TFR = abs(TFR);

            % Resize to 512×512 to match other transforms
            TFR = imresize(TFR, [512 512]);
            f = linspace(0, fs/2, 512);
            t = linspace(0, N/fs, 512);

        otherwise
            error("Unknown method");
    end
end
