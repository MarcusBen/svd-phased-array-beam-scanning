clear; clc;

N = 128;
M = 128;
rankKeep = 16;
scanAnglesDeg = linspace(0, 30, M);
thetaGridDeg = linspace(0, 90, 901);

[W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg);
assert(isequal(size(W), [N, M]));
assert(isequal(size(phaseDeg), [N, M]));
assert(all(abs(abs(W(:)) - 1) < 1e-12));

[Wc, coeff, basis, singularValues] = fig3_svd_compress(W, rankKeep);
assert(isequal(size(Wc), [N, M]));
assert(isequal(size(coeff), [rankKeep, M]));
assert(isequal(size(basis), [N, rankKeep]));
assert(numel(singularValues) == min(N, M));

P = fig3_array_pattern(W, thetaGridDeg);
Pc = fig3_array_pattern(Wc, thetaGridDeg);
assert(isequal(size(P), [numel(thetaGridDeg), M]));
assert(max(abs(max(P, [], 1) - 1)) < 1e-10);
assert(max(abs(max(Pc, [], 1) - 1)) < 1e-10);

metrics = fig3_pointing_metrics(P, Pc, thetaGridDeg, scanAnglesDeg);
assert(height(metrics) == M);
assert(all(isfinite(metrics.ErrorDeg)));
assert(mean(abs(metrics.ErrorDeg)) < 1.5);

paperScanAnglesDeg = [0 10 20 30];
paperThetaGridDeg = linspace(-50, 50, 1001);
[Wpaper, ~] = fig3_build_weights(32, paperScanAnglesDeg, 'sin');
Ppaper = fig3_array_pattern(Wpaper, paperThetaGridDeg, 'sin');
[~, paperPeakIdx] = max(Ppaper, [], 1);
paperPeakDeg = paperThetaGridDeg(paperPeakIdx);
assert(max(abs(paperPeakDeg - paperScanAnglesDeg)) <= 0.2);
