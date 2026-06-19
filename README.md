# 基于 SVD 降维的相控阵波束扫描复现

本项目复现论文 `Dimensionality reduced antenna array for beamforming/steering` 中 Fig.3 和 Fig.4 的主要工程流程，用于实验汇报：

- Fig.3：构造相控阵扫描权重矩阵，使用 SVD 做 rank-16 低秩压缩，并比较相位矩阵、远场扫描和 LIVG/K 系数。
- Fig.4：在 rank-4 设置下构造 LIVG，使用 PSO 选择代表向量，并给出 Transformer 预测 LIVG 的对照流程。

## 目录结构

```text
matlab/                     MATLAB 复现实验、绘图和测试
python/                     Transformer 数据处理、模型和测试
docs/                       实验报告、研究日志和报告图资源
results/20260619-1146/      最新一次报告版结果
scripts/                    辅助脚本
```

`results/` 只同步最新报告版结果目录 `results/20260619-1146/`；历史运行结果保留在本地但不纳入仓库。

## 最新结果

最新报告版结果位于 `results/20260619-1146/`。报告已增强为适合课程/导师汇报的版本：

- 增加实验背景与方法动机，说明为什么需要 SVD 降维、LIVG、PSO 和 Transformer。
- PDF 封面单独成页，页边距调整为更紧凑的 A4 汇报版式。
- 新增原文 Fig.3/Fig.4 与本实验复现图的结构性对比，展示基本复现关系。
- 删除报告末尾的“主要文件”附录，正文以结论结束。

报告仍保留更适合阅读的分组复现图：

- `fig3_report_phase_matrices.png`
- `fig3_report_farfield_comparison.png`
- `fig3_report_livg_coefficients.png`
- `fig4_report_weight_reconstruction.png`
- `fig4_report_farfield_reconstruction.png`
- `fig4_report_pso_livg.png`
- `fig4_report_transformer_flow.png`

新增原文对比图资产：

- `docs/assets/source-paper-fig3.png`
- `docs/assets/source-paper-fig4.png`

正式报告文件：

- `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
- `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
- `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`

## 运行方式

生成报告用复现图：

```powershell
matlab -batch "addpath(genpath('matlab')); setenv('RESULT_DIR','results/20260619-1146'); run('matlab/run_report_reproduction_figures.m');"
```

编译 LaTeX 报告：

```powershell
cd docs
xelatex -interaction=nonstopmode -halt-on-error 基于SVD降维的相控阵波束扫描复现实验报告.tex
xelatex -interaction=nonstopmode -halt-on-error 基于SVD降维的相控阵波束扫描复现实验报告.tex
```

运行 MATLAB 测试：

```powershell
matlab -batch "addpath(genpath('matlab')); results = runtests('matlab/tests'); assertSuccess(results); disp(table(results));"
```

运行 Python 测试：

```powershell
$env:PYTHONPATH='python'
py -m unittest discover -s python/tests -v
```

## 验证状态

最近一次报告版式增强后完成的验证：

- MATLAB 图像生成成功，日志见 `results/20260619-1146/logs/report_figures_split.log`。
- XeLaTeX 成功编译 14 页 A4 PDF 报告。
- PDF 已渲染预览并检查封面、摘要页、原文对比页、结果图页和最后结论页；最终报告没有“附录/主要文件”部分。
- `pdftotext` 检查确认 PDF 中不再包含“附录”或“主要文件”。
- MATLAB 测试通过：`test_composite_figures`、`test_fig3_core`、`test_fig4_livg`、`test_reproduction_trend_diagnostics`。

## Version Trace

- Pending local hash: none for this report-only upload batch.
- Git code commit hash: `c3ec873`.
- Published branch hash: pending push to `origin/main`; final branch tip will include hash-finalization metadata.
- Latest reviewed comments hash: none; `docs/comments.md` contains no hash-reviewed comments for the current version.
- Review status: current report version has not been independently hash-reviewed yet.

更多历史记录见 `docs/research-log.md`；评审记录见 `docs/comments.md`。
