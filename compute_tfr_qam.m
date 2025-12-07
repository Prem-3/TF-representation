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
%         x_wvd = decimate(x, 8);        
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
            
            TFR = abs(stockwell_transform_qam(x, 256));
            f = linspace(0, fs/2, size(TFR,1));
            t = linspace(0, length(x)/fs, size(TFR,2));


       case 'cwt'
            numFreqs = 256;
            [cfs, freqs] = cwt_qam(x, fs, numFreqs);
            TFR = abs(cfs);
            t  = linspace(0, N/fs, size(TFR,2));
            f  = freqs;



        case 'wvd'
    % --- Ensure correct type and shape ---
    x = double(x(:));
    N = length(x);

    % --- Downsample long signals for safety ---
    if N > 8192
        decFactor = ceil(N/4096);
        x = decimate(x, decFactor);
        fs = fs / decFactor;
    end

    % --- Try WVD normally ---
    try
        [TFR_raw, f, t] = wvd(x, fs);
        TFR = abs(TFR_raw);

    catch
        warning('WVD failed. Using fallback.');

        % --- Fallback TFR (safe dummy) ---
        TFR = zeros(256,256);
        f = linspace(0, fs/2, 256);
        t = linspace(0, length(x)/fs, 256);
    end

    % --- Resize final image to 512×512 for CNN ---
    TFR = imresize(TFR, [512 512]);

   % return;





        % otherwise
        %     error("Unknown method");
    end
end
