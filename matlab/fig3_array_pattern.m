function pattern = fig3_array_pattern(W, thetaGridDeg, angleConvention)
%FIG3_ARRAY_PATTERN Compute normalized ULA far-field magnitudes.
%   pattern is length(thetaGridDeg)-by-M, normalized independently per scan.

if nargin < 3
    angleConvention = 'cos';
end

N = size(W, 1);
elementIndex = 0:N-1;
steering = exp(-1j .* pi .* angle_projection(thetaGridDeg(:), angleConvention) .* elementIndex);
field = steering * W;
pattern = abs(field);
columnMax = max(pattern, [], 1);
columnMax(columnMax == 0) = 1;
pattern = pattern ./ columnMax;
end
