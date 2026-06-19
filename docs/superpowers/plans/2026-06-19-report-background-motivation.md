# Report Background Motivation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add presentation-friendly experiment background, method motivation, and a simple method-linkage diagram to the formal report.

**Architecture:** This is a docs-only update. The Markdown report and LaTeX report receive equivalent narrative changes; the LaTeX report also receives a compact TikZ workflow diagram so the compiled PDF is presentation-ready.

**Tech Stack:** Markdown, XeLaTeX, TikZ, existing report assets.

---

### Task 1: Inspect Current Report Structure

**Files:**
- Read: `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
- Read: `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`

- [ ] **Step 1: Locate existing summary and purpose sections**

Run:

```powershell
Select-String -Path 'docs/基于SVD降维的相控阵波束扫描复现实验报告.md' -Pattern '^## 摘要|^## 1\. 实验目的'
Select-String -Path 'docs/基于SVD降维的相控阵波束扫描复现实验报告.tex' -Pattern '\\section\\{摘要\\}|\\section\\{实验目的\\}'
```

Expected: Both files contain an abstract/summary area and an experiment-purpose section.

### Task 2: Update Markdown Report

**Files:**
- Modify: `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`

- [ ] **Step 1: Insert background and workflow text**

Add a new `## 1. 实验背景与方法动机` section after the abstract. Include the following workflow as a fenced text block:

```text
扫描角需求
  -> 阵列权重矩阵 W
  -> SVD 低秩压缩
  -> LIVG 代表向量选择
  -> K 系数组合重构
  -> PSO 优化选择
  -> Transformer 快速预测
  -> 重构波束扫描
```

- [ ] **Step 2: Renumber downstream Markdown sections**

Change existing section numbers so `实验目的` becomes section 2 and all later top-level numbered sections increment by one. Subsections under Fig.3, Fig.4, and result analysis should keep their local subsection numbering aligned with the new top-level section numbers.

- [ ] **Step 3: Verify Markdown narrative**

Run:

```powershell
Select-String -Path 'docs/基于SVD降维的相控阵波束扫描复现实验报告.md' -Pattern '实验背景与方法动机|SVD 低秩压缩|Transformer 快速预测'
```

Expected: The new background heading and workflow entries are present.

### Task 3: Update LaTeX Report

**Files:**
- Modify: `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`

- [ ] **Step 1: Confirm TikZ availability**

Inspect the preamble and add `\usepackage{tikz}` and `\usetikzlibrary{arrows.meta,positioning}` if they are not already present.

- [ ] **Step 2: Insert background section**

Add a `\section{实验背景与方法动机}` after the abstract. Include the same motivation logic as the Markdown report.

- [ ] **Step 3: Add compact workflow diagram**

Add a `figure` environment with TikZ nodes for:

```text
扫描角需求, 权重矩阵 W, SVD 压缩, LIVG 选择, K 系数重构, PSO 优化, Transformer 预测, 波束扫描重构
```

Expected: The diagram fits on one page in the compiled PDF.

### Task 4: Compile And Inspect PDF

**Files:**
- Read/write generated PDF: `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`
- Read/write generated preview images under: `results/20260619-1146/artifacts/latex-preview/`

- [ ] **Step 1: Compile with XeLaTeX twice**

Run:

```powershell
xelatex -interaction=nonstopmode -halt-on-error -output-directory=docs docs\基于SVD降维的相控阵波束扫描复现实验报告.tex
xelatex -interaction=nonstopmode -halt-on-error -output-directory=docs docs\基于SVD降维的相控阵波束扫描复现实验报告.tex
```

Expected: Both commands exit successfully and update the PDF.

- [ ] **Step 2: Render PDF preview**

Run:

```powershell
pdftoppm -png -r 120 docs\基于SVD降维的相控阵波束扫描复现实验报告.pdf results\20260619-1146\artifacts\latex-preview\report-background-page
```

Expected: Preview PNG files are generated.

- [ ] **Step 3: Inspect first pages**

Open the first rendered preview pages and verify the new background section and workflow diagram are legible and not overlapping.

### Task 5: Final Verification

**Files:**
- Read: `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
- Read: `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
- Read: `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`

- [ ] **Step 1: Check changed files**

Run:

```powershell
git status --short
git diff --stat
```

Expected: Only report docs, generated PDF/preview outputs, and this plan are changed.

- [ ] **Step 2: Confirm no experiment code changed**

Run:

```powershell
git diff --name-only | Select-String -Pattern '^matlab/|^python/|^scripts/'
```

Expected: No output.
