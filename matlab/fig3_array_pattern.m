function pattern = fig3_array_pattern(W, thetaGridDeg)
%FIG3_ARRAY_PATTERN Compute normalized ULA far-field magnitudes.
%   pattern is length(thetaGridDeg)-by-M, normalized independently per scan.

arguments
    W (:, :) double
    thetaGridDeg (1, :) double
end

N = size(W, 1);
elementIndex = 0:N-1;
steering = exp(-1j .* pi .* cosd(thetaGridDeg(:)) .* elementIndex);
field = steering * W;
pattern = abs(field);
columnMax = max(pattern, [], 1);
columnMax(columnMax == 0) = 1;
pattern = pattern ./ columnMax;
end
