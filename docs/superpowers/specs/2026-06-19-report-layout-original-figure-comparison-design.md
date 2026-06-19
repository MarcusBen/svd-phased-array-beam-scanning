# Report Layout And Original Figure Comparison Design

## Goal

Revise the formal experiment report so it is cleaner for presentation use and more directly
shows that Fig. 3 and Fig. 4 were basically reproduced against the source paper.

## Scope

- Update the formal Markdown report:
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
- Update the matching LaTeX report:
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
- Recompile the matching PDF report:
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.pdf`
- Add source-paper Fig. 3 and Fig. 4 image assets under `docs/assets/` if they can be fetched
  from the article page without modifying or cropping them.
- Do not change MATLAB, Python, or script experiment code.

## Required Report Changes

1. Put the cover on its own page.
   - Use a LaTeX `titlepage` block.
   - Start abstract and keywords after the cover page.
   - Keep the Markdown title readable and separate from the abstract.

2. Reduce page margins.
   - Change LaTeX geometry from `2.6cm` on all sides to `2.1cm` on all sides.
   - Keep A4 paper size.

3. Add a source-figure comparison section.
   - Add a section after the experiment settings and before the Fig. 3 reproduction section.
   - Show original Fig. 3 next to or immediately before the reproduced Fig. 3 composite image.
   - Show original Fig. 4 next to or immediately before the reproduced Fig. 4 composite image.
   - Add a short comparison table covering phase matrix, far-field scan, LIVG/K coefficients,
     PSO/LIVG optimization, and Transformer flow.
   - State that the comparison is structural and phenomenological, not a pixel-level copy.

4. Remove the final appendix/main-files section.
   - Delete the Markdown `附录：主要文件` section and its table.
   - Delete the LaTeX appendix section `主要文件` and its table.

## Source Figure Handling

The source paper is:

Xia, S., Zhao, M., Ma, Q. et al. Dimensionality reduced antenna array for
beamforming/steering. Communications Engineering 5, 38 (2026).
DOI: `10.1038/s44172-026-00588-6`.

Use the full, unmodified original Fig. 3 and Fig. 4 images from the source article if available.
Label them clearly as source-paper figures and include the paper citation in the captions.
Avoid cropping, relabeling, or altering the source images.

## Verification

- Compile the LaTeX report with XeLaTeX twice.
- Render the PDF pages to PNG preview images.
- Inspect the cover, source-comparison pages, result-figure pages, and final page.
- Confirm the PDF has no final appendix/main-files section.
- Confirm no files under `matlab/`, `python/`, or `scripts/` changed.
