function c = correlation(a,b)
    a = double(a);
    b = double(b);
    c = sum(sum(a*transpose(b))) / sqrt(sum(sum(a*transpose(a)))*sum(sum(b*transpose(b))));
end

