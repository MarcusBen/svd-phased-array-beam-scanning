# 基于 SVD 降维的相控阵波束扫描复现实验报告

## 摘要

本文围绕论文《Dimensionality reduced antenna array for beamforming/steering》中 Fig.3 和 Fig.4 的核心仿真流程进行复现实验。实验以一维均匀线阵为对象，首先构造不同扫描角下的阵列权重矩阵，然后使用奇异值分解（SVD）对权重矩阵进行低秩压缩，并进一步通过线性无关虚拟组（LIVG）和粒子群优化（PSO）选择代表性向量，实现低维控制下的波束扫描。最后，结合 Transformer 结构给出快速生成 LIVG 的示意性结果，用于对照 Fig.4 中的深度学习流程。

复现实验结果表明，SVD 压缩后权重矩阵仍能保持主要波束扫描特征；在 Fig.4 设置下，PSO 选择的 LIVG 可以重构出与理想波束扫描相近的远场模式。生成的 Fig.3 和 Fig.4 复现图在面板组织、数据流程和主要物理现象上与原文图像保持一致，可作为实验汇报中的主要结果图。

## 1. 实验目的

本实验的目标是复现原文 Fig.3 与 Fig.4 所展示的两个关键过程：

1. **Fig.3：SVD 降维压缩。** 验证阵列扫描权重矩阵可以用较低秩表示，并观察低秩重构前后的相位矩阵、远场波束和系数变化。
2. **Fig.4：LIVG 构建与优化。** 在低秩权重矩阵基础上选择少量线性无关向量，使用 PSO 优化 LIVG，使其能够较好地重构目标波束扫描结果。
3. **Transformer 辅助生成。** 参考原文思路，将权重矩阵作为输入，通过 Transformer 模型预测 LIVG 选择结果，用于展示快速生成 LIVG 的流程。

## 2. 方法原理

### 2.1 阵列权重矩阵

对于一维均匀线阵，不同扫描角对应不同的阵元相位分布。将多个扫描角下的阵列权重按列排列，可以得到一个复数权重矩阵：

```text
W = [w(theta_1), w(theta_2), ..., w(theta_M)]
```

其中 `N` 表示阵元数量，`M` 表示扫描步数。矩阵的每一列对应一个扫描方向下的阵列激励向量。

### 2.2 SVD 降维

对权重矩阵进行奇异值分解：

```text
W = U S V*
```

保留前 `r` 个主要奇异值，可以得到低秩重构矩阵：

```text
W_r = U_r S_r V_r*
```

如果主要奇异值已经覆盖大部分能量，则 `W_r` 可以在较小误差下逼近原始权重矩阵，从而减少后续控制和计算复杂度。

### 2.3 LIVG 重构

在低秩矩阵中选择若干列作为线性无关虚拟组 `C`，其余扫描状态可以通过系数矩阵 `K` 表示：

```text
C K = W_r
```

其中 `C` 表示选出的 LIVG 向量，`K` 表示不同扫描状态下各 LIVG 向量的组合系数。实际系统中，`K` 的幅度范围和相位范围会影响放大器和移相器的实现难度。

### 2.4 PSO 优化

等间隔选择 LIVG 是最直接的方法，但不同列组合会影响重构误差和系数范围。实验使用 PSO 在候选扫描步中搜索较优 LIVG，使重构远场尽量接近理想远场，同时保持系数范围处于可实现区间。

### 2.5 Transformer 预测

为减少逐次优化的计算量，实验按照原文 Fig.4 的思路构造深度学习流程：将阵列权重矩阵转换为固定尺寸输入特征，经 Transformer 编码后输出 LIVG 选择结果。该流程用于快速得到可用于波束重构的向量组合。

## 3. 实验设置

| 项目 | Fig.3 设置 | Fig.4 设置 |
|---|---:|---:|
| 阵列类型 | 一维均匀线阵 | 一维均匀线阵 |
| 阵元数 `N` | 128 | 16 |
| 扫描步数 `M` | 128 | 128 |
| 扫描范围 | 0° 到 30° | 0° 到 30° |
| 保留秩 | 16 | 4 |
| LIVG 数量 | 16 | 4 |
| 优化方法 | 等间隔 LIVG | PSO + Transformer |

实验环境为 Windows 11、MATLAB R2025b、Python 3.11 与 PyTorch。图像绘制主要由 MATLAB 完成，Transformer 训练与预测由 Python 完成。

## 4. Fig.3 复现实验

Fig.3 展示了 `N = 128` 阵列在 0° 到 30° 扫描范围内的 SVD 降维结果。实验先构造原始相位矩阵，再保留前 16 个奇异值进行低秩重构，并比较理想远场与重构远场。

### 4.1 相位矩阵压缩

![Fig.3 phase matrices](assets/fig3-report-phase-matrices-20260619.png)

图中将 Fig.3(a) 原始相位矩阵与 Fig.3(b) SVD 重构矩阵并排比较。可以看到，两者都保持了随扫描角连续变化的条纹结构，说明 rank = 16 的低秩表示已经保留了权重矩阵中的主要相位信息。

### 4.2 远场扫描对比

![Fig.3 far-field comparison](assets/fig3-report-farfield-comparison-20260619.png)

该图对应 Fig.3(d) 与 Fig.3(e)。理想远场与 SVD 重构远场在主瓣位置、扫描方向和整体包络上保持一致，表明 SVD 压缩没有破坏阵列波束扫描的主要物理特征。

### 4.3 LIVG 与 K 系数

![Fig.3 LIVG coefficients](assets/fig3-report-livg-coefficients-20260619.png)

该图对应 Fig.3(c)、Fig.3(f) 和 Fig.3(g)。LIVG 向量的远场模式覆盖了 0° 到 30° 的扫描区间，系数 `K` 的幅度和相位则给出了由少量 LIVG 组合出连续扫描状态的权重变化过程。

定量结果显示，随着保留秩增加，低秩矩阵误差快速下降；当 rank = 16 时，矩阵相对误差约为 `2.07 x 10^-5`，已经能够很好地恢复原始扫描权重矩阵。

## 5. Fig.4 复现实验

Fig.4 展示了在 `N = 16`、rank = 4 的设置下，如何从 SVD 压缩矩阵中构造 LIVG，并使用 PSO 与 Transformer 完成波束扫描重构。

### 5.1 权重矩阵与 LIVG 重构

![Fig.4 weight reconstruction](assets/fig4-report-weight-reconstruction-20260619.png)

该图对应 Fig.4(a)、Fig.4(c) 和 Fig.4(d)。输入权重矩阵经过 SVD 压缩后形成低秩目标矩阵，再由 PSO 选择的 LIVG 进行重构。三张矩阵保持相近的相位条纹结构，说明 LIVG 能够承担低维控制向量的作用。

### 5.2 远场重构与代表性波束

![Fig.4 far-field reconstruction](assets/fig4-report-farfield-reconstruction-20260619.png)

该图对应 Fig.4(b)、Fig.4(e) 和 Fig.4(h)。LIVG 重构远场能够跟随理想远场完成扫描；代表性扫描角的曲线进一步显示，重构波束与理想波束在主瓣位置上保持一致。

### 5.3 PSO 收敛与 LIVG 模式

![Fig.4 PSO LIVG](assets/fig4-report-pso-livg-20260619.png)

该图对应 Fig.4(f) 和 Fig.4(g)。PSO 搜索过程中目标函数快速下降并趋于稳定，优化得到的 LIVG 向量形成了可用于波束组合的代表性远场模式。

### 5.4 Transformer 生成流程与波束对比

![Fig.4 Transformer flow](assets/fig4-report-transformer-flow-20260619.png)

该图对应 Fig.4(i)--Fig.4(k)。训练数据由阵列参数、权重矩阵和 PSO 标签构成，Transformer 用于预测 LIVG 选择结果；波束对比显示，Transformer 输出可以形成与 PSO 结果相近的扫描趋势。

## 6. 结果分析

### 6.1 SVD 压缩效果

Fig.3 的结果说明，相控阵扫描权重矩阵具有明显的低秩结构。保留主要奇异值后，矩阵相位分布和远场主瓣扫描趋势基本不变，说明 SVD 可用于减少阵列控制维度。

### 6.2 LIVG 重构效果

Fig.4 的结果说明，在 rank = 4 的条件下，选择 4 个合适的 LIVG 向量后，可以通过线性组合重构多个扫描方向。与直接控制 16 个阵元相比，该方法将主动控制维度降至 4，仍能保持主要波束扫描能力。

### 6.3 PSO 与 Transformer

PSO 负责在候选向量中搜索较优 LIVG，适合离线优化；Transformer 则学习从阵列参数到 LIVG 选择的映射关系，适合快速生成候选结果。两者结合后，可以形成“优化生成数据、模型快速预测”的工作流程。

## 7. 结论

本实验完成了原文 Fig.3 和 Fig.4 的主要仿真复现。结果表明：

1. 阵列扫描权重矩阵可以通过 SVD 进行有效降维。
2. 低秩矩阵中的少量 LIVG 向量可以重构连续扫描状态。
3. PSO 能够优化 LIVG 选择，使重构远场与理想远场保持接近。
4. Transformer 可以作为快速生成 LIVG 的辅助模型，用于减少重复优化开销。

整体来看，SVD 降维、LIVG 重构、PSO 优化和 Transformer 预测构成了一条完整的低复杂度波束扫描复现流程，复现图与原文 Fig.3、Fig.4 在结构和现象上保持一致，能够支撑本次实验汇报。

## 附录：主要文件

| 内容 | 路径 |
|---|---|
| Fig.3 分组图 | `results/20260619-1146/images/fig3_report_*.png` |
| Fig.4 分组图 | `results/20260619-1146/images/fig4_report_*.png` |
| 图像生成脚本 | `matlab/run_report_reproduction_figures.m` |
| 复合图核心函数 | `matlab/fig_make_paper_style_composites.m` |
| SVD 构造函数 | `matlab/fig3_svd_compress.m` |
| LIVG 重构函数 | `matlab/fig4_livg_reconstruct.m` |
| Transformer 模型 | `python/drcao_transformer/model.py` |
