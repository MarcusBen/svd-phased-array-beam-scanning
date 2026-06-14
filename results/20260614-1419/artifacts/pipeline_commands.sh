# paper-style-composites
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_paper_style_composite_figures.m')

# surrogate-label-dataset
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419' LABEL_N_VALUES='8,12,16' LABEL_RANK_VALUES='2:4' LABEL_MAX_SCAN_DEG_VALUES='15,30' LABEL_SEEDS='11,17' LABEL_SWARM_SIZE='20' LABEL_ITERATIONS='200' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_fig4_surrogate_label_dataset.m')

# transformer-train-rank-2
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/train_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --output-dir /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-2 --max-cases 12 --epochs 180 --positive-weight auto --learning-rate 0.001 --seed 7 --label-smoothing-sigma 0.0 --rank-filter 2

# transformer-predict-rank-2
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/predict_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --model-path /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-2/livg_transformer_smoke.pt --output-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_2_predictions.csv --max-cases 12 --candidate-pool 128 --constrained-search beam --beam-width 4096 --rank-filter 2

# transformer-train-rank-3
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/train_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --output-dir /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-3 --max-cases 12 --epochs 180 --positive-weight auto --learning-rate 0.001 --seed 7 --label-smoothing-sigma 0.0 --rank-filter 3

# transformer-predict-rank-3
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/predict_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --model-path /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-3/livg_transformer_smoke.pt --output-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_3_predictions.csv --max-cases 12 --candidate-pool 128 --constrained-search beam --beam-width 4096 --rank-filter 3

# transformer-train-rank-4
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/train_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --output-dir /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-4 --max-cases 12 --epochs 180 --positive-weight auto --learning-rate 0.001 --seed 7 --label-smoothing-sigma 0.0 --rank-filter 4

# transformer-predict-rank-4
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python/predict_transformer_livg.py --label-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_surrogate_label_dataset_labels.csv --model-path /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/data/transformer-rank-4/livg_transformer_smoke.pt --output-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_4_predictions.csv --max-cases 12 --candidate-pool 128 --constrained-search beam --beam-width 4096 --rank-filter 4

# transformer-combine-per-rank
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/scripts/combine_transformer_predictions.py --output-csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_beam_predictions.csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_2_predictions.csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_3_predictions.csv /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_rank_4_predictions.csv

# transformer-evaluate
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419' PREDICTION_CSV='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419/tables/fig4_transformer_beam_predictions.csv' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_fig4_transformer_prediction_evaluation.m')

# trend-diagnostics
RESULT_DIR='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419' /Applications/MATLAB_R2026a.app/bin/matlab -batch addpath(genpath('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab')); run('/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/matlab/run_reproduction_trend_diagnostics.m')

# reproduction-status
PYTHONPATH='/Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/python' /Users/bbb/.local/bin/python3 /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/scripts/summarize_reproduction_status.py --result-dir /Users/bbb/Documents/Codex/天线理论/基于SVD降维的相控阵波束扫描复现/results/20260614-1419
