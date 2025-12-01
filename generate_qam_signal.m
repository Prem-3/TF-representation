function x = generate_qam_signal(M, signal_samples,fs)

sps=8;              % samples per symbol
beta = 0.25;        % roll-off factor
rrcSpan = 6;        % RRC filter span   
k = log2(M);
data = randi([0 M-1], signal_samples, 1);

qamSymbols = qammod(data, M, 'UnitAveragePower', true);

txFilt = rcosdesign(beta, rrcSpan, sps, 'sqrt');

x_up = upfirdn(qamSymbols, txFilt, sps, 1);

% x = x_up(rrcSpan*sps+1:end-rrcSpan*sps);

x = x_up / max(abs(x_up));   % return real-valued signal
end
