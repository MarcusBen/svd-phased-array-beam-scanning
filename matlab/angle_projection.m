function projected = angle_projection(angleDeg, angleConvention)
%ANGLE_PROJECTION Project steering angle for ULA array calculations.
%   Supports 'cos' and 'sin' conventions.

arguments
    angleDeg (:, :) double
    angleConvention (1, 1) string
end

switch lower(angleConvention)
    case "cos"
        projected = cosd(angleDeg);
    case "sin"
        projected = sind(angleDeg);
    otherwise
        error('angle_projection:unknownAngleConvention', ...
            'angleConvention must be ''cos'' or ''sin''.');
end
end
