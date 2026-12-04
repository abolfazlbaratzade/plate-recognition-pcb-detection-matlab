function [binary_pic] = mybinaryfun(pic,th)
    [rows cols] = size(pic);
    for i = 1:1:rows
        for j = 1:1:cols
            if pic(i,j)>th
                pic(i,j) = 1;
            else
                pic(i,j) = 0;
            end
        end
    end
    
    binary_pic = pic;
end

