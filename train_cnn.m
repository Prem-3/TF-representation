function train_cnn(dataset_root, image_size, qam_classes)
% train_cnn: load images and train a CNN using transfer learning (ResNet-18).
% dataset_root: root folder created by main.m
% image_size: [H W]
% qam_classes: vector of classes included (e.g., [16,64,256])

% Build imageDatastore across transforms and classes
imds = imageDatastore(dataset_root, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

% Filter only the QAM class labels we're interested in (labels are nested under transform)
% Labels look like: 'stft','spectrogram',..., and nested folders contain 'QAM16' etc.
% We'll set the final label to only QAM class (extract last folder name)
labels = cellfun(@(p) split(p, filesep), imds.Files, 'UniformOutput', false);
finalLabels = strings(numel(imds.Files),1);
for i = 1:numel(imds.Files)
    parts = labels{i};
    % parts example: {..., 'stft', 'QAM16', 'stft_QAM16_0001.png'} depending on path
    % find 'QAM' substring
    qam_idx = find(contains(parts, 'QAM'), 1, 'last');
    if isempty(qam_idx)
        finalLabels(i) = "unknown";
    else
        finalLabels(i) = parts{qam_idx};
    end
end
imds.Labels = categorical(finalLabels);

% Remove unknowns if any
validIdx = imds.Labels ~= "unknown";
imds = subset(imds, find(validIdx));

% Split into train/val/test
[imdsTrain, imdsRest] = splitEachLabel(imds, 0.7, 'randomized');
[imdsVal, imdsTest] = splitEachLabel(imdsRest, 0.5, 'randomized');

% Image augmentation
pixelRange = [-30 30];
imageAugmenter = imageDataAugmenter( ...
    'RandXReflection',true, ...
    'RandXTranslation', pixelRange, ...
    'RandYTranslation', pixelRange);

augimdsTrain = augmentedImageDatastore([image_size 3], imdsTrain, 'DataAugmentation', imageAugmenter);
augimdsVal   = augmentedImageDatastore([image_size 3], imdsVal);
augimdsTest  = augmentedImageDatastore([image_size 3], imdsTest);

% Try transfer learning with resnet18 if available
if exist('resnet18','file')
    net = resnet18();
    lgraph = layerGraph(net);
    % Replace final layers for our number of classes
    numClasses = numel(categories(imdsTrain.Labels));
    newFCLayer = fullyConnectedLayer(numClasses,'Name','new_fc','WeightLearnRateFactor',10,'BiasLearnRateFactor',10);
    newClassLayer = classificationLayer('Name','new_classoutput');

    % Find names
    lgraph = replaceLayer(lgraph, 'fc1000', newFCLayer);
    lgraph = replaceLayer(lgraph, 'ClassificationLayer_predictions', newClassLayer);

    options = trainingOptions('sgdm', ...
        'MiniBatchSize', 32, ...
        'MaxEpochs', 8, ...
        'InitialLearnRate', 1e-4, ...
        'Shuffle', 'every-epoch', ...
        'ValidationData', augimdsVal, ...
        'ValidationFrequency', 50, ...
        'Verbose', true, ...
        'Plots','training-progress');

    netTransfer = trainNetwork(augimdsTrain, lgraph, options);
    trainedNet = netTransfer;
else
    % Fallback: small custom CNN
    fprintf('resnet18 not found — training a small custom CNN (fallback)\n');
    layers = [
        imageInputLayer([image_size 3])
        convolution2dLayer(3,16,'Padding','same')
        batchNormalizationLayer
        reluLayer
        maxPooling2dLayer(2,'Stride',2)

        convolution2dLayer(3,32,'Padding','same')
        batchNormalizationLayer
        reluLayer
        maxPooling2dLayer(2,'Stride',2)

        convolution2dLayer(3,64,'Padding','same')
        batchNormalizationLayer
        reluLayer
        globalAveragePooling2dLayer

        fullyConnectedLayer(numel(categories(imdsTrain.Labels)))
        softmaxLayer
        classificationLayer];

    options = trainingOptions('sgdm', ...
        'MiniBatchSize', 64, ...
        'MaxEpochs', 12, ...
        'InitialLearnRate', 1e-3, ...
        'Shuffle','every-epoch', ...
        'ValidationData', augimdsVal, ...
        'ValidationFrequency', 50, ...
        'Verbose', true, ...
        'Plots','training-progress');

    trainedNet = trainNetwork(augimdsTrain, layers, options);
end

% Evaluate on test set
YPred = classify(trainedNet, augimdsTest);
YTest = imdsTest.Labels;
accuracy = mean(YPred == YTest);
fprintf('Test accuracy: %.2f%%\n', 100*accuracy);

% Save trained network
save('trained_tfr_cnn.mat','trainedNet','accuracy');

end
