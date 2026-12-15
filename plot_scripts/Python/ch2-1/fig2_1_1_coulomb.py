# -*- coding: utf-8 -*-
"""fig2-1-1 庫侖定律示意圖（§2.1.1）

兩點電荷 q_e、q_t，分別標出兩電荷所受之靜電力與位置向量 r = p - p_c。
  (a) repel  : +q_e, +q_t（同號相斥，箭頭朝外）
  (b) attract: +q_e, -q_t（異號相吸，箭頭朝內）
力的標記：q_t 所受為 f_e，q_e 所受為 -f_e（作用力與反作用力）。

輸出：thesis/figures/ch2/ch2-1/fig2-1-1_coulomb_{repel,attract}.{pdf,png}
執行：python plot_scripts/Python/ch2-1/fig2_1_1_coulomb.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch

plt.rcParams.update({
    "font.family": "Times New Roman",
    "mathtext.fontset": "custom",        # 數學字改用 Times New Roman（使用者指定 2026-12-03：數字與英文一律 Times）
    "mathtext.rm": "Times New Roman",
    "mathtext.it": "Times New Roman:italic",
    "mathtext.bf": "Times New Roman:bold",
    "pdf.fonttype": 42,                  # 內嵌 TrueType，文字可選取
    "ps.fonttype": 42,
})

OUT = Path(__file__).resolve().parents[3] / "figures" / "ch2" / "ch2-1"
OUT.mkdir(parents=True, exist_ok=True)

R = 0.55            # 圓半徑
D = 4.0             # 兩圓心距離
L_ARROW = 1.1       # 力箭頭長度
FS = 16             # 字級
COLOR = {"+": "#f4c7c3", "-": "#c6d9f1"}   # 正電荷淡紅、負電荷淡藍


def draw(kind: str) -> None:
    sign_t = "+" if kind == "repel" else "-"
    fig, ax = plt.subplots(figsize=(4.2, 1.9))
    ax.set_aspect("equal")
    ax.axis("off")

    xe, xt, y = 0.0, D, 0.0
    for x, sign, lab in [(xe, "+", r"$+q_e$"), (xt, sign_t, rf"${sign_t}q_t$")]:
        ax.add_patch(Circle((x, y), R, facecolor=COLOR[sign], edgecolor="black", lw=1.2, zorder=2))
        ax.text(x, y, lab, ha="center", va="center", fontsize=FS, zorder=3)

    # 力箭頭：從圓緣出發；repel 朝外、attract 朝內（指向對方）
    arrow_kw = dict(arrowstyle="-|>", mutation_scale=16, lw=1.6, color="black", zorder=3)
    if kind == "repel":
        segs = [((xe - R, y), (xe - R - L_ARROW, y)), ((xt + R, y), (xt + R + L_ARROW, y))]
    else:
        segs = [((xe + R, y), (xe + R + L_ARROW, y)), ((xt - R, y), (xt - R - L_ARROW, y))]
    labels = [r"$-\mathbf{f}_e$", r"$\mathbf{f}_e$"]
    for (p0, p1), lab in zip(segs, labels):
        ax.add_patch(FancyArrowPatch(p0, p1, **arrow_kw))
        ax.text((p0[0] + p1[0]) / 2, y + 0.22, lab, ha="center", va="bottom", fontsize=FS)

    # 位置向量 r：圓下方，自 q_e 指向 q_t，兩端加延伸短線
    yr = y - R - 0.45
    for x in (xe, xt):
        ax.plot([x, x], [y - R - 0.12, yr - 0.12], color="black", lw=0.8)
    ax.add_patch(FancyArrowPatch((xe, yr), (xt, yr), arrowstyle="-|>", mutation_scale=12,
                                 lw=1.0, color="black", shrinkA=0, shrinkB=0))
    ax.text((xe + xt) / 2, yr - 0.12, r"$\mathbf{r}$", ha="center", va="top", fontsize=FS)

    ax.set_xlim(-R - L_ARROW - 0.3, D + R + L_ARROW + 0.3)
    ax.set_ylim(yr - 0.65, y + R + 0.35)

    stem = OUT / f"fig2-1-1_coulomb_{kind}"
    fig.savefig(stem.with_suffix(".pdf"), bbox_inches="tight", pad_inches=0.02)
    fig.savefig(stem.with_suffix(".png"), dpi=400, bbox_inches="tight", pad_inches=0.02)
    plt.close(fig)
    print("saved", stem)


if __name__ == "__main__":
    for k in ("repel", "attract"):
        draw(k)
