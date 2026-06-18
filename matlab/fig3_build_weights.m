function [W, phaseDeg] = fig3_build_weights(N, scanAnglesDeg, angleConvention)
%FIG3_BUILD_WEIGHTS Build ideal ULA beam-steering weights for Fig. 3.
%   W is N-by-M, where each column is one scan-state excitation vector.

if nargin < 3
    angleConvention = 'cos';
end

elementIndex = (0:N-1).';
phaseRad = pi .* elementIndex .* angle_projection(scanAnglesDeg, angleConvention);
W = exp(1j .* phaseRad);
phaseDeg = rad2deg(angle(W));
end
