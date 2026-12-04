clear all;
clc;

[file,path] = uigetfile({'*.jpg;*.JPG;*.png;*.bmp'}); %step 1
s = [path,file];
image = imread(s);
image = imresize(image,[300 500]); %step 2
imshow(image);

image = mygrayfun(image); %step 3
imshow(image);

threshold = graythresh(image)*255;
image = ~mybinaryfun(image,threshold); %step 4
imshow(image);

image_bw = myremoveobject(image,200); %step 5
background = myremoveobject(image_bw, 3000);
image_bw = image_bw - background;
imshow(image_bw);

[L,Ne] = mysegmentation(image_bw); %step 6
load english_train_set; %step 7
totalLetters = size(train, 2);

final_output = [];



for n=1:Ne
    [r,c] = find(L==n);
    Y = image_bw(min(r):max(r), min(c):max(c));
    Y = imresize(Y, [42, 24]);
    
    ro = zeros(1, totalLetters);
    for k=1:totalLetters
        ro(k) = corr2(train{1,k}, Y);
    end
    
    [MAXRO, pos] = max(ro);
    if MAXRO > 0.45
        out = cell2mat(train(2, pos));
        final_output = [out final_output];
    end
end

fprintf("The plate : %s\n",final_output); %step 8

fid = fopen('p1_plate.txt', 'w');
fprintf(fid, '%s%s\n',"The plate : ", final_output);
fclose(fid);
disp("The plate saved as p1_plate.txt.")

