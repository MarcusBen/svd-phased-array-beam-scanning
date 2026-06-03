function [W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg)
%FIG3_BUILD_WEIGHTS Build ideal ULA beam-steering weights for Fig. 3.
%   W is N-by-M, where each column is one scan-state excitation vector.

arguments
    N (1, 1) double {mustBeInteger, mustBePositive}
    scanAnglesDeg (1, :) double
end

elementIndex = (0:N-1).';
phaseRad = pi .* elementIndex .* cosd(scanAnglesDeg);
W = exp(1j .* phaseRad);
phaseDeg = rad2deg(angle(W));
end
