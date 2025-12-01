% clc;
% clear;
% close all;
% 
% %% ----------------------------
% % Simulation Parameters
% % ----------------------------
% fs = 2000;              % Sampling frequency
% N  = 5000;              % Number of QAM symbols
% M_list = [16 64 256];   % Modulation orders
% 
% methods = ["stft","spectrogram","stockwell","cwt","wvd"];
% 
% %% ----------------------------
% % Loop over M = 16, 64, 256 QAM
% % ----------------------------
% for M = M_list
% 
%     fprintf("\nProcessing %d-QAM...\n", M);
% 
%     %% ----------- Generate QAM Signal ----------
%     data = randi([0 M-1], N, 1);                   % Random data
%     modSignal = qammod(data, M, 'UnitAveragePower', true);
% 
%     % Upsample for smoother TFR
%     x = resample(real(modSignal), 4, 1);
% 
%     t = (0:length(x)-1) / fs;
% 
%     %% ----------- Process each TFR Method ----------
%     for method = methods
% 
%         fprintf("   --> Computing %s...\n", upper(method));
%         [TFR, tt, ff] = compute_tfr(x, fs, method);
% 
%         %% ----------- Plot ----------
%         figure;
%         imagesc(tt, ff, abs(TFR));
%         axis xy;
%         colormap jet;
%         colorbar;
% 
%         title(sprintf("TFR: %d-QAM using %s", M, upper(method)), "FontWeight", "bold");
%         xlabel("Time (s)");
%         ylabel("Frequency (Hz)");
%     end
% end
% 
% 
% %% ======================================================================
% %          FUNCTION FOR TIME–FREQUENCY ANALYSIS
% % ======================================================================
% function [TFR, t, f] = compute_tfr(x, fs, method)
% 
% switch lower(method)
% 
%     %% ---------------- STFT ----------------
%     case "stft"
%         win = hamming(256);
%         overlap = 200;
%         Nfft = 512;
%         [TFR, f, t] = stft(x, fs, "Window", win, ...
%             "OverlapLength", overlap, "FFTLength", Nfft);
%         TFR = abs(TFR);
%         f = f';
% 
%     %% ---------------- Spectrogram ----------------
%     case "spectrogram"
%         win = hamming(256);
%         overlap = 200;
%         Nfft = 512;
%         [S, f, t] = spectrogram(x, win, overlap, Nfft, fs);
%         TFR = abs(S);
% 
%     %% ---------------- Stockwell Transform ----------------
%     case "stockwell"
%         TFR = st(x');           % S-transform from Stockwell Toolbox
%         TFR = abs(TFR);
%         f = linspace(0, fs/2, size(TFR,1));
%         t = (0:size(TFR,2)-1)/fs;
% 
%     %% ---------------- CWT (Fallback if no toolbox) ----------------
%     case "cwt"
%         if exist('cwt','file') == 2
%             [cfs, f] = cwt(x, fs);
%             TFR = abs(cfs);
%             t = (0:length(x)-1)/fs;
%         else
%             % Fallback: pseudo-CWT using STFT
%             win = hamming(128);
%             [S, f, t] = spectrogram(x, win, 120, 256, fs);
%             TFR = abs(S);
%         end
% 
%     %% ---------------- Wigner–Ville ----------------
%     case "wvd"
%         [TFR, t, f] = wvd(x, fs);
%         TFR = abs(TFR);
% 
%     otherwise
%         error("Unknown method: %s", method);
% end
% 
% end
%%

% % clear; clc; close all;
% % 
% % %% Parameters
% % fs = 10e3;         % Sampling frequency
% % N  = 2048;         % Samples per symbol sequence
% % M_list = [16,64,256];
% % 
% % methods = {'stft', 'spectrogram', 'stockwell', 'cwt', 'wvd'};
% % 
% % %% Generate and analyze each QAM signal
% % for M = M_list
% % 
% %     % ----- Generate QAM -----
% %     x = generate_qam_signal(M, N);
% % 
% %     for m = 1:length(methods)
% %         method = methods{m};
% % 
% %         % Compute TFR
% %         [TFR, t, f] = compute_tfr_qam(x, fs, method);
% % 
% %         % ----- Plot -----
% %         figure;
% %         imagesc(t, f, abs(TFR));
% %         axis xy;
% %         xlabel("Time (s)");
% %         ylabel("Frequency (Hz)");
% %         title(sprintf("%d-QAM using %s", M, upper(method)));
% %         colorbar;
% %     end
% % end
% main.m
% End-to-end pipeline:
% 1) Generate QAM signals (16,64,256)
% 2) Compute TF (all transforms)
% 3) Save normalized TF images (224x224 RGB)
% 4) Train CNN on generated dataset
%
% Reference uploaded image: /mnt/data/adc4673b-3a46-411d-a1ee-c6c5a30f2629.png

clear; 
clc; 
close all;

%% Configuration (edit these as needed)
fs = 10e3;                     % sampling frequency
signal_samples = 2048;         % symbol count before shaping (symbols, not samples)
transforms = {'stft','spectrogram','stockwell','cwt','wvd'};
qam_classes = [16];
image_size = [224 224];        % [height width]
numInstancesPerClass = 1;    % how many examples per class (per transform)
dataset_root = fullfile(pwd, 'dataset_tf_images'); % saved images here

% Clean/create dataset folder
if exist(dataset_root,'dir')
    fprintf('Removing existing dataset folder (comment this line if you want to keep it)\n');
    rmdir(dataset_root,'s');
end
mkdir(dataset_root);

%% Generate dataset
rng(0); % reproducible

for qi = 1:numel(qam_classes)
    M = qam_classes(qi);
    class_name = sprintf('QAM%d', M);
    for tr = 1:numel(transforms)
        method = transforms{tr};
        out_dir = fullfile(dataset_root, method, class_name);
        if ~exist(out_dir,'dir')
            mkdir(out_dir);
        end

        fprintf('Generating images for %s / %s: %d instances\n', method, class_name, numInstancesPerClass);

        for inst = 1:numInstancesPerClass
            % Generate shaped QAM signal (complex baseband)
            x = generate_qam_signal(M, signal_samples, fs);

            % Compute TFR matrix
            [TFR, tvec, fvec] = compute_tfr_qam(x, fs, method);

            % Standardize: make TFR real and positive for image
            % (abs for complex-valued transforms)
            T = abs(TFR);

            % Convert to image (normalized, resized, saved)
            filename = fullfile(out_dir, sprintf('%s_%s_%04d.png', method, class_name, inst));
            tfr_to_image(T, filename, image_size);
        end
    end
end

fprintf('Dataset generation complete. Saved to: %s\n', dataset_root);

%% Train CNN (will load dataset from dataset_root)
train_cnn(dataset_root, image_size, qam_classes);

