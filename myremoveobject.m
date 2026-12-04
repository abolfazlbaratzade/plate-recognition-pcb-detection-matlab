function output = myremoveobject(input, n)
    [rows, cols] = size(input);              % image dimensions
    visited = zeros(rows, cols);             % keeps track of checked pixels
    output = input;                          % final processed image
    
    neighbors = [1 0; -1 0; 0 1; 0 -1];      % 4-connected neighborhood
    
    for i = 1:rows
        for j = 1:cols
            
            % If pixel is foreground and not yet visited
            if input(i,j) == 1 && visited(i,j) == 0
                
                list = [i j];                % store all pixels of this component
                visited(i,j) = 1;            % mark as visited
                count = 1;                   % number of pixels in this component
                
                k = 1;                       % index of current pixel in 'list'
                while k <= size(list, 1)
                    r = list(k, 1);
                    c = list(k, 2);
                    
                    % check all 4 neighbors
                    for t = 1:4
                        rr = r + neighbors(t, 1);
                        cc = c + neighbors(t, 2);
                        
                        % inside image boundary
                        if rr >= 1 && rr <= rows && cc >= 1 && cc <= cols
                            
                            % if neighbor is part of same component
                            if input(rr, cc) == 1 && visited(rr, cc) == 0
                                visited(rr, cc) = 1;      % mark as visited
                                list = [list; rr cc];    % add to list
                                count = count + 1;
                            end
                        end
                    end
                    k = k + 1;
                end
                
                % remove component if too small
                if count < n
                    for t = 1:size(list, 1)
                        output(list(t, 1), list(t, 2)) = 0;
                    end
                end
            end
        end
    end
end
