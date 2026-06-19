# Report Layout And Original Figure Comparison Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Update the report layout, remove the appendix, and add source-paper Fig. 3/Fig. 4 comparison against the reproduced figures.

**Architecture:** This is a report-only change. The LaTeX report controls the compiled PDF layout; the Markdown report mirrors the same content for source readability. Original paper figures are stored as unmodified assets under `docs/assets/`.

**Tech Stack:** Markdown, XeLaTeX, TikZ/graphicx, Poppler `pdftoppm`, Nature article image assets.

---

### Task 1: Fetch Source-Paper Figure Assets

**Files:**
- Create: `docs/assets/source-paper-fig3.png`
- Create: `docs/assets/source-paper-fig4.png`

- [ ] **Step 1: Discover original figure image URLs**

Run:

```powershell
$html = Invoke-WebRequest -UseBasicParsing 'https://www.nature.com/articles/s44172-026-00588-6'
$html.Content | Select-String -Pattern 's44172-026-00588-6_Fig3|s44172-026-00588-6_Fig4'
```

Expected: URLs or HTML fragments referencing source Fig. 3 and Fig. 4 image assets.

- [ ] **Step 2: Download the original full figure images without editing**

Run `Invoke-WebRequest` for the discovered Fig. 3 and Fig. 4 asset URLs and save them to the target filenames.

- [ ] **Step 3: Verify files exist**

Run:

```powershell
Get-Item docs/assets/source-paper-fig3.png,docs/assets/source-paper-fig4.png | Select-Object Name,Length
```

Expected: Both files exist and have non-zero length.

### Task 2: Update Markdown Report

**Files:**
- Modify: `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`

- [ ] **Step 1: Add visual title-page separation**

Keep the top title, add a short metadata block below it, and keep the abstract starting after a horizontal rule.

- [ ] **Step 2: Add source comparison section**

Insert `## 5. 与原文图的对比` after experiment settings. Include source Fig. 3, reproduced Fig. 3 composite, source Fig. 4, reproduced Fig. 4 composite, and a short comparison table.

- [ ] **Step 3: Renumber later Markdown sections**

Increment Fig. 3, Fig. 4, result analysis, and conclusion section numbers after the new comparison section.

- [ ] **Step 4: Remove final appendix**

Delete the `## 附录：主要文件` section and table.

### Task 3: Update LaTeX Report

**Files:**
- Modify: `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`

- [ ] **Step 1: Make the cover a standalone page**

Replace `\maketitle` with a `titlepage` environment and keep abstract on the next page.

- [ ] **Step 2: Reduce margins**

Change geometry to `left=2.1cm,right=2.1cm,top=2.1cm,bottom=2.1cm`.

- [ ] **Step 3: Add source comparison section**

Insert `\section{与原文图的对比}` after experiment settings. Add four figures using:

```tex
\includegraphics[width=\textwidth]{source-paper-fig3.png}
\includegraphics[width=\textwidth]{fig3-report-reproduction-20260619.png}
\includegraphics[width=\textwidth]{source-paper-fig4.png}
\includegraphics[width=\textwidth]{fig4-report-reproduction-20260619.png}
```

Add a compact comparison table.

- [ ] **Step 4: Remove appendix**

Delete `\appendix`, `\section{主要文件}`, and the final table.

### Task 4: Compile And Visually Verify

**Files:**
- Modify: `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`

- [ ] **Step 1: Compile twice**

Run:

```powershell
xelatex -interaction=nonstopmode -halt-on-error -output-directory=docs docs\基于SVD降维的相控阵波束扫描复现实验报告.tex
xelatex -interaction=nonstopmode -halt-on-error -output-directory=docs docs\基于SVD降维的相控阵波束扫描复现实验报告.tex
```

Expected: Both commands exit 0.

- [ ] **Step 2: Render preview pages**

Run:

```powershell
pdftoppm -png -r 120 docs\基于SVD降维的相控阵波束扫描复现实验报告.pdf results\20260619-1146\artifacts\latex-preview\report-layout-page
```

Expected: Preview PNG files are generated.

- [ ] **Step 3: Inspect representative pages**

Open the cover, comparison pages, result pages, and final page. Verify no overlap, clipped images, or final appendix remains.

### Task 5: Final Checks

**Files:**
- Read: all changed files

- [ ] **Step 1: Check status and diff scope**

Run:

```powershell
git status --short
git diff --stat
git diff --name-only | Select-String -Pattern '^matlab/|^python/|^scripts/'
```

Expected: No MATLAB, Python, or scripts files changed.
