clear all;
clc;

[file,path] = uigetfile({'*.jpg;*.JPG;*.png;*.bmp'});
s = [path,file];

picture = imread(s);

picture = imresize(picture,[300,500]);

picture = rgb2gray(picture);

threshold = graythresh(picture);
picture_bw = ~imbinarize(picture, threshold);

picture_bw = bwareaopen(picture_bw, 500);
background = bwareaopen(picture_bw, 5000);
picture_bw = picture_bw - background;

[L,Ne] = bwlabel(picture_bw);

load persion_train_set;
totalLetters = size(train, 2);

final_output = [];
t = [];

for n=1:Ne
    [r,c] = find(L==n);
    
    Y = picture_bw(min(r):max(r), min(c):max(c));
   
    Y = imresize(Y, [42, 24]);
    
    ro = zeros(1, totalLetters);
    
    for k=1:totalLetters
        ro(k) = corr2(train{1,k}, Y);
    end
    [MAXRO, pos] = max(ro);

    if MAXRO > 0.45
        out = cell2mat(train(2, pos));
        final_output = [final_output out];
    end
end

fprintf("The plate : %s\n",final_output); % step 8

fid = fopen('p2_plate.txt', 'w');
fprintf(fid, '%s%s\n',"The plate : ", final_output);
fclose(fid);
disp("The plate saved as p2_plate.txt.")
