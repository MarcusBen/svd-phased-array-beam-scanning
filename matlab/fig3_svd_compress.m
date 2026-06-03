function [Wc, coeff, basis, singularValues] = fig3_svd_compress(W, rankKeep)
%FIG3_SVD_COMPRESS Reconstruct a complex weight matrix with truncated SVD.

arguments
    W (:, :) double
    rankKeep (1, 1) double {mustBeInteger, mustBePositive}
end

[U, S, V] = svd(W, "econ");
maxRank = min(size(W));
if rankKeep > maxRank
    error("fig3_svd_compress:rankTooLarge", ...
        "rankKeep must be <= min(size(W)).");
end

basis = U(:, 1:rankKeep);
Sr = S(1:rankKeep, 1:rankKeep);
Vr = V(:, 1:rankKeep);
coeff = Sr * Vr';
Wc = basis * coeff;
singularValues = diag(S);
end
