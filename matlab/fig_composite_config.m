function config = fig_composite_config()
%FIG_COMPOSITE_CONFIG Central settings for paper-style composite figures.

config = struct();

config.Fig3N = 128;
config.Fig3M = 128;
config.Fig3RankKeep = 16;
config.Fig3AngleConvention = 'cos';
config.Fig3ScanAnglesDeg = linspace(0, 30, config.Fig3M);
config.Fig3ThetaMeshDeg = linspace(0, 90, 501);
config.Fig3ThetaZoomDeg = linspace(0, 30, 301);

config.Fig4N = 16;
config.Fig4M = 128;
config.Fig4RankKeep = 4;
config.Fig4AngleConvention = 'sin';
config.Fig4ScanAnglesDeg = linspace(0, 30, config.Fig4M);
config.Fig4ThetaMeshDeg = linspace(-50, 50, 501);
config.Fig4PsoSwarmSize = 20;
config.Fig4PsoIterations = 200;
config.Fig4PsoSeed = 17;
config.Fig4KConstraintMax = 20;
end
