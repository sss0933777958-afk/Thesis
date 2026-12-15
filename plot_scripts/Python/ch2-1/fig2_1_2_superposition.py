# -*- coding: utf-8 -*-
"""fig2-1-2 疊加原理示意圖（§2.1.1）

N_e = 3 個點電荷 q_e1, q_e2, q_e3（位於 p_c1, p_c2, p_c3）同時作用於位於 p 之測試電荷 +q_t。
  - 虛線箭頭：位置向量 r_i = p - p_ci（由第 i 個點電荷指向測試電荷）
  - 細實線箭頭：各點電荷單獨作用之分力 f_ei（依式 (2.1)，以實際 1/r^2 比例繪製）
  - 粗彩色箭頭：合力 f_e = sum f_ei（式 (2.4)）
三個點電荷皆取正（同號相斥），使分力不與 r_i 虛線重疊；方向與大小皆依庫侖定律實際計算（k_e = 1）。

輸出：thesis/figures/ch2/ch2-1/fig2-1-2_superposition.{pdf,png}
執行：python plot_scripts/Python/ch2-1/fig2_1_2_superposition.py
"""
from pathlib import Path

import numpy as np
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
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

OUT = Path(__file__).resolve().parents[3] / "figures" / "ch2" / "ch2-1"
OUT.mkdir(parents=True, exist_ok=True)

R = 0.42                     # 圓半徑
FS = 15                      # 字級
SCALE = 16.0                 # 力向量繪圖比例（1/r^2 -> 長度）
COLOR = {1: "#f4c7c3", -1: "#c6d9f1"}
C_RES = "#c0392b"            # 合力顏色

P_T = np.array([0.0, 0.0])   # 測試電荷位置 p
# (位置 p_ci, 電荷符號) —— 經角度搜尋，使三個分力與合力方向彼此分開
SRC = [(np.array([-2.96, 1.33]), +1),
       (np.array([-1.51, 3.03]), +1),
       (np.array([-1.03, -2.40]), +1)]
# 標籤偏移（手調，避免重疊）
F_LAB_OFF = [(0.12, -0.30), (0.20, -0.28), (0.12, 0.30)]
R_LAB_OFF = [(0.0, 0.28), (0.30, 0.05), (-0.30, 0.0)]


def arrow(ax, p0, p1, **kw):
    style = dict(arrowstyle="-|>", mutation_scale=14, lw=1.3, color="black", shrinkA=0, shrinkB=0)
    style.update(kw)
    ax.add_patch(FancyArrowPatch(tuple(p0), tuple(p1), **style))


def main() -> None:
    fig, ax = plt.subplots(figsize=(4.6, 3.9))
    ax.set_aspect("equal")
    ax.axis("off")

    forces = []
    for i, (pc, s) in enumerate(SRC, start=1):
        r = P_T - pc
        n = np.linalg.norm(r)
        f = s * r / n**3 * SCALE            # 測試電荷為 +，故力方向 = sign(q_ei) * r_i
        forces.append(f)

        # 位置向量 r_i：虛線自點電荷中心畫起（被圓蓋住 → 與圓緣相接），
        # 箭頭頭部另以實線繪製，尖端恰落在測試電荷圓緣（虛線樣式套到箭頭會使尖端缺角、碰不到圓）
        u = r / n
        end = P_T - u * R
        ax.plot([pc[0], end[0]], [pc[1], end[1]], color="0.35", lw=0.9, linestyle=(0, (4, 3)), zorder=1)
        arrow(ax, end - u * 0.25, end, lw=0.9, mutation_scale=11, color="0.35", zorder=1)
        mid = pc + r * 0.5
        ax.text(*(mid + R_LAB_OFF[i - 1]), rf"$\mathbf{{r}}_{i}$", ha="center", va="center",
                fontsize=FS - 1, color="0.25")

        # 點電荷
        sign = "+" if s > 0 else "-"
        ax.add_patch(Circle(pc, R, facecolor=COLOR[s], edgecolor="black", lw=1.1, zorder=4))
        ax.text(*pc, rf"${sign}q_{{e_{i}}}$", ha="center", va="center", fontsize=FS - 2, zorder=5)

    # 分力 f_ei：由測試電荷中心出發（圓遮住起點）
    for i, f in enumerate(forces, start=1):
        arrow(ax, P_T, P_T + f, lw=1.4, zorder=3)
        ax.text(*(P_T + f + F_LAB_OFF[i - 1]), rf"$\mathbf{{f}}_{{e_{i}}}$", ha="center", va="center", fontsize=FS)

    # 合力 f_e：粗彩色箭頭
    res = sum(forces)
    arrow(ax, P_T, P_T + res, lw=2.4, color=C_RES, mutation_scale=18, zorder=3)
    ax.text(*(P_T + res + np.array([0.28, 0.12])), r"$\mathbf{f}_e$", ha="center", va="center",
            fontsize=FS + 1, color=C_RES)

    # 測試電荷
    ax.add_patch(Circle(P_T, R, facecolor=COLOR[1], edgecolor="black", lw=1.1, zorder=4))
    ax.text(*P_T, r"$+q_t$", ha="center", va="center", fontsize=FS - 2, zorder=5)

    ax.set_xlim(-3.6, 3.6)
    ax.set_ylim(-3.0, 3.6)

    stem = OUT / "fig2-1-2_superposition"
    fig.savefig(stem.with_suffix(".pdf"), bbox_inches="tight", pad_inches=0.02)
    fig.savefig(stem.with_suffix(".png"), dpi=400, bbox_inches="tight", pad_inches=0.02)
    plt.close(fig)
    print("saved", stem, "forces:", [np.round(f, 2) for f in forces], "res:", np.round(res, 2))


if __name__ == "__main__":
    main()
