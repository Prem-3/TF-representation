fs = 1000;               % Sampling frequency (samples per second)
t = 0:1/fs:1-1/fs;       % Time vector of length 1 second

% Create a signal with multiple frequency components
x = sin(2*pi*50*t) + 0.5*sin(2*pi*120*t) + sin(2*pi*300*t);

% Add some noise to simulate a more realistic signal
x = x + 0.3*randn(size(t));