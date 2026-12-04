clc;
close all;

[file,path] = uigetfile({'*.jpg;*.JPG;*.png;*.bmp'});
s = [path,file];

picture = imread(s);

hsvP = rgb2hsv(picture);                     % convert to HSV
H=hsvP(:,:,1); S=hsvP(:,:,2); V=hsvP(:,:,3); % extract channels

mask = (H>0.55 & H<0.75 & S>0.4 & V>0.2);    % blue color mask

colSum = sum(mask,1);                        % count blue pixels per column
[~, x] = max(colSum);                        % find column with max blue

rowsBlue = find(mask(:,x));                  % rows where blue exists in that column
y1 = rowsBlue(1);                            % top of blue region
y2 = rowsBlue(end);                          % bottom of blue region

h = int16((y2-y1)*1.1);                      % estimate plate height
w = h*5;                                      % plate width = 5×height

plate = [x y1 w h];                           % define crop box
plate(3) = min(plate(3), size(picture,2)-plate(1)); % clamp width to image boundary

plate_pic = imcrop(picture,plate);

plate_pic = imresize(plate_pic,[300,500]);

plate_pic = rgb2gray(plate_pic);

threshold = graythresh(plate_pic);
plate_pic_bw = ~imbinarize(plate_pic, threshold);

subplot(2,2,1);imshow(plate_pic_bw);

plate_pic_bw = bwareaopen(plate_pic_bw, 500);
subplot(2,2,2);imshow(plate_pic_bw);
background = bwareaopen(plate_pic_bw, 7000);
subplot(2,2,3);imshow(background);
plate_pic_bw = plate_pic_bw - background;
subplot(2,2,4);imshow(plate_pic_bw);
%imshow(plate_pic_bw);

[L,Ne] = bwlabel(plate_pic_bw);

load persion_train_set;
totalLetters = size(train, 2);

final_output = [];
t = [];

for n=1:Ne
    [r,c] = find(L==n);
    
    Y = plate_pic_bw(min(r):max(r), min(c):max(c));
   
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

fid = fopen('p3_plate.txt', 'w');
fprintf(fid, '%s%s\n',"The plate : ", final_output);
fclose(fid);
disp("The plate saved as p3_plate.txt.")


