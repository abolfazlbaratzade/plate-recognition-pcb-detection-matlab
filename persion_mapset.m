
files = dir("Map set Farsi");
files([1,2]) = [];
len = length(files);
train = cell(2,len);

for i=1:len
    train{1,i} = imread(['Map set Farsi','\',files(i).name]);
    train{2,i} = files(i).name(1);
end

save persion_train_set train;