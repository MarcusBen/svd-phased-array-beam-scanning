# paper-style-composites
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_paper_style_composite_figures.m')

# surrogate-label-dataset
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_fig4_surrogate_label_dataset.m')

# transformer-train
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/train_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/tables/fig4_surrogate_label_dataset_labels.csv --output-dir /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/data/transformer-smoke --max-cases 21 --epochs 3

# transformer-predict
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/predict_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/tables/fig4_surrogate_label_dataset_labels.csv --model-path /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/data/transformer-smoke/livg_transformer_smoke.pt --output-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/tables/fig4_transformer_beam_predictions.csv --max-cases 21 --candidate-pool 128 --constrained-search beam --beam-width 4096

# transformer-evaluate
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314' PREDICTION_CSV='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314/tables/fig4_transformer_beam_predictions.csv' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_fig4_transformer_prediction_evaluation.m')

# trend-diagnostics
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1314' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_reproduction_trend_diagnostics.m')
