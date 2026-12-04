clc
clear all
% --- Load IC image ---
[file,path] = uigetfile({'*.jpg;*.JPG;*.png;*.bmp'});
IC_pic_rgb = imread([path,file]);

% --- Load PCB image ---
[file,path] = uigetfile({'*.jpg;*.JPG;*.png;*.bmp'});
PCB_pic_rgb = imread([path,file]);

% --- Convert to grayscale ---
IC_pic  = rgb2gray(IC_pic_rgb);
PCB_pic = rgb2gray(PCB_pic_rgb);

% --- Binarize and invert (components become white=1) ---
IC_pic  = ~imbinarize(IC_pic);
PCB_pic = ~imbinarize(PCB_pic);

% --- Create reversed (180° rotated) version of IC template ---
IC_pic_rev = zeros(size(IC_pic));
[IC_rows, IC_cols]   = size(IC_pic);
[PCB_rows, PCB_cols] = size(PCB_pic);

for i = 1:IC_rows
    for j = 1:IC_cols
        IC_pic_rev(i,j) = IC_pic(IC_rows-i+1, IC_cols-j+1); % rotate template
    end
end
IC_pic_rev = uint8(IC_pic_rev);

% --- Sliding window correlation map ---
corr_list = zeros(PCB_rows - IC_rows, PCB_cols - IC_cols);
for i = 1:(PCB_rows - IC_rows)
    for j = 1:(PCB_cols - IC_cols)
        % correlation with original template
        c = correlation(IC_pic, PCB_pic(i:i+IC_rows-1, j:j+IC_cols-1));
        
        % correlation with rotated template
        c_rev = correlation(IC_pic_rev, PCB_pic(i:i+IC_rows-1, j:j+IC_cols-1));
        
        % keep best match
        corr_list(i,j) = max(c, c_rev);
    end
end

% --- Keep only column-wise maximum correlations ---
corr_size = size(corr_list);
max_col_corr = max(corr_list);
for j = 1:corr_size(2)
    for i = 1:corr_size(1)
        if corr_list(i,j) < max_col_corr(j)
            corr_list(i,j) = 0; % suppress weak matches
        end
    end
end

% --- Draw detections on RGB PCB image ---
pcb_drawed = PCB_pic_rgb;
for i = 1:corr_size(1)
    for j = 1:corr_size(2)
        % detection threshold
        if corr_list(i,j) > 0.99          
            % detected box coordinates
            r_end = min(i + IC_rows - 1, PCB_rows);
            c_end = min(j + IC_cols - 1, PCB_cols);
            
            % draw blue rectangle (thick edges)
            pcb_drawed(i:min(i+2, r_end), j:c_end, 1:2) = 0;
            pcb_drawed(i:min(i+2, r_end), j:c_end, 3)   = 255;
            
            pcb_drawed(max(r_end-2, 1):r_end, j:c_end, 1:2) = 0;
            pcb_drawed(max(r_end-2, 1):r_end, j:c_end, 3)   = 255;
            
            pcb_drawed(i:r_end, j:min(j+2, c_end), 1:2) = 0;
            pcb_drawed(i:r_end, j:min(j+2, c_end), 3)   = 255;
            
            pcb_drawed(i:r_end, max(c_end-2,1):c_end, 1:2) = 0;
            pcb_drawed(i:r_end, max(c_end-2,1):c_end, 3)   = 255;
            
            % suppress neighborhood to avoid duplicate detections
            r_sup_start = max(1, i - floor(IC_rows/2));
            r_sup_end   = min(corr_size(1), i + floor(IC_rows/2));
            c_sup_start = max(1, j - floor(IC_cols/2));
            c_sup_end   = min(corr_size(2), j + floor(IC_cols/2));
            corr_list(r_sup_start:r_sup_end, c_sup_start:c_sup_end) = 0;
        end
    end
end

imshow(pcb_drawed);
title('Detected Components');
