from __future__ import annotations

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "docs" / "assets"


def crop(path: Path, box: tuple[int, int, int, int]) -> Image.Image:
    return Image.open(path).convert("RGB").crop(box)


def make_sheet(
    source: Path,
    crops: list[tuple[int, int, int, int]],
    output: Path,
    *,
    columns: int = 2,
    padding: int = 24,
) -> None:
    pieces = [crop(source, box) for box in crops]
    max_w = max(piece.width for piece in pieces)
    max_h = max(piece.height for piece in pieces)
    rows = (len(pieces) + columns - 1) // columns

    canvas = Image.new(
        "RGB",
        (
            columns * max_w + (columns + 1) * padding,
            rows * max_h + (rows + 1) * padding,
        ),
        "white",
    )

    for index, piece in enumerate(pieces):
        row = index // columns
        col = index % columns
        x = padding + col * (max_w + padding) + (max_w - piece.width) // 2
        y = padding + row * (max_h + padding) + (max_h - piece.height) // 2
        canvas.paste(piece, (x, y))

    output.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(output, optimize=True)
    print(f"wrote {output.relative_to(ROOT)} {canvas.size[0]}x{canvas.size[1]}")


def make_single(source: Path, box: tuple[int, int, int, int], output: Path) -> None:
    piece = crop(source, box)
    output.parent.mkdir(parents=True, exist_ok=True)
    piece.save(output, optimize=True)
    print(f"wrote {output.relative_to(ROOT)} {piece.size[0]}x{piece.size[1]}")


def main() -> None:
    fig3 = ASSETS / "source-paper-fig3.png"
    fig4 = ASSETS / "source-paper-fig4.png"

    make_sheet(
        fig3,
        [
            (70, 25, 335, 305),
            (350, 25, 630, 305),
        ],
        ASSETS / "source-fig3-phase-matrices.png",
        columns=2,
    )
    make_sheet(
        fig3,
        [
            (15, 330, 635, 790),
            (690, 330, 1270, 790),
        ],
        ASSETS / "source-fig3-farfield-scanning.png",
        columns=2,
    )
    make_sheet(
        fig3,
        [
            (785, 25, 1195, 330),
            (115, 805, 615, 1200),
            (780, 805, 1265, 1200),
        ],
        ASSETS / "source-fig3-livg-k-coefficients.png",
        columns=2,
    )

    make_sheet(
        fig4,
        [
            (500, 15, 775, 205),
        ],
        ASSETS / "source-fig4-weight-livg-reconstruction.png",
        columns=1,
    )
    make_sheet(
        fig4,
        [
            (125, 45, 470, 300),
            (810, 40, 1220, 300),
            (915, 285, 1180, 545),
        ],
        ASSETS / "source-fig4-farfield-reconstruction.png",
        columns=2,
    )
    make_single(
        fig4,
        (120, 285, 1185, 865),
        ASSETS / "source-fig4-pso-transformer-flow.png",
    )
    make_sheet(
        fig4,
        [
            (150, 285, 430, 470),
            (465, 285, 760, 470),
        ],
        ASSETS / "source-fig4-pso-livg.png",
        columns=2,
    )
    make_single(
        fig4,
        (170, 520, 1185, 865),
        ASSETS / "source-fig4-transformer-generation.png",
    )


if __name__ == "__main__":
    main()
