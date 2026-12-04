function [pic_gray] = mygrayfun(pic_color)

    pic_gray = 0.299*pic_color(:,:,1) + 0.587*pic_color(:,:,2) + 0.114*pic_color(:,:,3);
end

