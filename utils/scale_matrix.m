function mat = scale_matrix(S)
% SCALE_MATRIX  5x5 matrix of a per-condition struct.
%   mat = scale_matrix(S) turns S.(MxAy) into a matrix with rows = milk
%   level M1..M5 and columns = lighting direction A1..A5.

mat = nan(5, 5);
for M = 1:5
    for A = 1:5
        mat(M, A) = S.(sprintf('M%dA%d', M, A));
    end
end
end
