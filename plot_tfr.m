function plot_tfr(TFR, t, f, method)

figure;
imagesc(t, f, TFR);
axis xy;
xlabel('Time (s)');
ylabel('Frequency (Hz)');
title(['Time-Frequency Representation: ', upper(method)]);
colorbar;

end
