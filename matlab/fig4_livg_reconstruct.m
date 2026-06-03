function [Bhat, K, C] = fig4_livg_reconstruct(B, indices)
%FIG4_LIVG_RECONSTRUCT Reconstruct target matrix B from selected LIVG columns.

arguments
    B (:, :) double
    indices (1, :) double {mustBeInteger, mustBePositive}
end

if max(indices) > size(B, 2)
    error('fig4_livg_reconstruct:indexTooLarge', ...
        'LIVG indices must not exceed the number of columns in B.');
end

C = B(:, indices);
K = pinv(C) * B;
Bhat = C * K;
end
