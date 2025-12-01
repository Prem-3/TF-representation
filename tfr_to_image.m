function tfr_to_image(T, filename, image_size)
% tfr_to_image: normalize a TF matrix and save a 224x224 RGB image.
%   T - time-frequency matrix (freq x time)
%   filename - full path to save PNG
%   image_size - [H W], e.g., [224 224]

% Ensure positive real
S = abs(T);

% Log-compress to reduce dynamic range (optional)
S = log1p(S);

% Normalize to [0,1]
S = S - min(S(:));
if max(S(:))~=0
    S = S ./ max(S(:));
end

% Resize to requested size (use imresize - frequency axis -> rows)
S_resized = imresize(S, image_size, 'bilinear');

% Convert to RGB by replicating (channel-wise) or apply a colormap
img = repmat(uint8(255 * S_resized), [1 1 3]);

% Ensure directory exists
[folder, ~, ~] = fileparts(filename);
if ~exist(folder,'dir')
    mkdir(folder);
end

% Save PNG
imwrite(img, filename);
end
