# Report Background Motivation Design

## Goal

Strengthen the formal experiment report for a course or advisor presentation by adding enough
background and method motivation for the audience to understand why SVD, LIVG, PSO, and
Transformer appear in one workflow.

## Scope

- Update the formal Markdown report:
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.md`
- Update the matching LaTeX report:
  - `docs/基于SVD降维的相控阵波束扫描复现实验报告.tex`
- Keep MATLAB and Python experiment code unchanged.
- Keep the existing Fig. 3 and Fig. 4 result figures unchanged.
- Add one method-linkage diagram suitable for a presentation report.
- Recompile the PDF report after the text and diagram changes.

## Report Changes

Add a new section before the current experiment-purpose section:

- explain that phased-array beam scanning requires a different complex excitation vector for
  each scan direction;
- explain that many elements and many scan states produce a large weight matrix, increasing
  storage, control, and optimization cost;
- explain that adjacent scan directions are physically continuous and correlated, which makes
  a low-dimensional representation plausible;
- motivate SVD as the tool that exposes and preserves the dominant low-rank structure;
- motivate LIVG as the step that turns an abstract low-rank matrix into a small group of
  representative control vectors;
- motivate PSO as a practical search method for choosing better representative vectors;
- motivate Transformer as a fast surrogate for repeated LIVG selection after offline labels
  are available.

Revise the abstract and experiment-purpose text lightly so the new background does not feel
bolted on.

## Diagram

Add a simple one-row workflow diagram in the LaTeX report:

`Scan requirement -> Weight matrix W -> SVD compression -> LIVG selection -> K reconstruction -> PSO optimization -> Transformer prediction -> Reconstructed beam scanning`

The Markdown report should include the same workflow as a fenced text diagram so it remains
readable without requiring generated image assets.

## Verification

- Compile the LaTeX report with XeLaTeX twice.
- Render or inspect the PDF to confirm the new section and diagram fit cleanly.
- Check that Markdown and LaTeX versions contain the same background logic.
- Leave experiment code and existing figure assets unchanged.
