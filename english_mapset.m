
files = dir("P1_Map Set");
files([1,2]) = [];
len = length(files);
train = cell(2,len);

for i=1:len
    train{1,i} = imread(['P1_Map Set','\',files(i).name]);
    train{2,i} = files(i).name(1);
end

save english_train_set train;