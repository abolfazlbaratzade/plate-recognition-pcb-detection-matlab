function [FinalLabelMat, numObjects] = mysegmentation(picture)
[rows, cols] = size(picture);

LabelMat = zeros(rows, cols);      % stores labels for each component
visited = zeros(rows, cols);       % to mark visited pixels
currentLabel = 0;

% 4-connected neighborhood
neighbors = [1 0; -1 0; 0 1; 0 -1];

% -------------------------------------------------------------
% 1) Connected-component labeling (manual BFS)
% -------------------------------------------------------------
for i = 1:rows
    for j = 1:cols
        
        if picture(i,j)==1 && visited(i,j)==0
            
            currentLabel = currentLabel + 1;
            list = [i j];
            visited(i,j) = 1;
            LabelMat(i,j) = currentLabel;
            k = 1;
            
            while k <= size(list,1)
                r = list(k,1);
                c = list(k,2);
                
                for t = 1:4
                    rr = r + neighbors(t,1);
                    cc = c + neighbors(t,2);
                    
                    if rr>=1 && rr<=rows && cc>=1 && cc<=cols
                        if picture(rr,cc)==1 && visited(rr,cc)==0
                            visited(rr,cc) = 1;
                            LabelMat(rr,cc) = currentLabel;
                            list = [list; rr cc];
                        end
                    end
                end
                k = k + 1;
            end
        end
    end
end

numObjects = currentLabel;

% -------------------------------------------------------------
% 2) Find rightmost column for each component
% -------------------------------------------------------------
rightMostCol = zeros(numObjects, 1);

for i = 1:rows
    for j = 1:cols
        lbl = LabelMat(i,j);
        if lbl > 0 && j > rightMostCol(lbl)
            rightMostCol(lbl) = j;
        end
    end
end

% -------------------------------------------------------------
% 3) Sorting by rightmost column (descending)
% -------------------------------------------------------------
sortedLabels = (1:numObjects)';            % *** FIXED ***
[~, idx] = sort(rightMostCol, 'descend');  % indices for ordering

sortedLabels = sortedLabels(idx);
rightMostCol = rightMostCol(idx);

% -------------------------------------------------------------
% 4) Mapping old labels -> new labels (after sorting)
% -------------------------------------------------------------
mapLabels = zeros(numObjects, 1);
for newLbl = 1:numObjects
    oldLbl = sortedLabels(newLbl);
    mapLabels(oldLbl) = newLbl;
end

% -------------------------------------------------------------
% 5) Build final labeled matrix
% -------------------------------------------------------------
FinalLabelMat = zeros(rows, cols);
for i = 1:rows
    for j = 1:cols
        old_lbl = LabelMat(i,j);
        if old_lbl > 0
            FinalLabelMat(i,j) = mapLabels(old_lbl);
        end
    end
end

end
