function [TFR, t, f] = compute_tfr(x, fs, method, config)

switch lower(method)

    % ---------------------------------------------------------
    case 'stft'
        n_fft    = config.n_fft;
        window   = config.window;
        noverlap = config.noverlap;

        [S, f, t] = spectrogram(x, window, noverlap, n_fft, fs);
        TFR = abs(S);

    % ----------------------------------------  -----------------
    case 'spectrogram'
        n_fft    = config.n_fft;
        window   = config.window;
        noverlap = config.noverlap;

        [S, f, t] = spectrogram(x, window, noverlap, n_fft, fs);
        TFR = 20*log10(abs(S)+eps);     % dB scaled

    % ---------------------------------------------------------
  %   case 'stockwell'
  %       % Stockwell transform
  %       ST = strand(x);                 % Or strand(x)
  %       TFR = abs(ST);
  %       t = (0:size(ST,2)-1)/fs;
  %       f = linspace(0, fs/2, size(ST,1));

        case 'stockwell'
    ST = stockwell_transform(x);
    TFR = abs(ST);
    t = (0:size(ST,2)-1)/fs;
    f = linspace(0, fs/2, size(ST,1));

    % ---------------------------------------------------------
    % case 'cwt'
    %     [cfs, f] = cwt(x, fs);
    %     TFR = abs(cfs);
    %     t = (0:length(x)-1) / fs;
    case 'cwt'
    [cwt_mat, freq_vector] = cwt_custom(x, fs);
    TFR = cwt_mat;
    f = freq_vector;
    t = (0:length(x)-1) / fs;

    % ---------------------------------------------------------
    case 'wvd'
        [TFR, t, f] = wvd(x, fs);

    % ---------------------------------------------------------
    otherwise
        error('Unknown method. Choose stft, spectrogram, stockwell, cwt, or wvd');
end

end
