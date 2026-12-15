# -*- coding: utf-8 -*-
"""fig3-2-2 磁珠之總磁矩與外加磁場之關係（§3.2，式 (3.5) m = ᴹg_B b）

一顆磁珠（球），自磁珠中心沿斜方向畫出總磁矩 m（紅，同圖 3.1 之磁矩色），
磁珠旁畫一支與其平行之外加磁場 b（黑），表示 m 與 b 同方向（ᴹg_B > 0）。
箭頭長度僅為示意，m 與 b 單位不同，長度比無物理意義。

輸出：thesis/figures/ch3/ch3-2/fig3-2-2_bead_moment.{pdf,png}
執行：python plot_scripts/Python/ch3-2/fig3_2_2_bead_moment.py
"""
from pathlib import Path

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch

plt.rcParams.update({
    "font.family": "Times New Roman",
    "mathtext.fontset": "custom",
    "mathtext.rm": "Times New Roman",
    "mathtext.it": "Times New Roman:italic",
    "mathtext.bf": "Times New Roman:bold",
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

OUT = Path(__file__).resolve().parents[3] / "figures" / "ch3" / "ch3-2"
OUT.mkdir(parents=True, exist_ok=True)

FS = 12                                   # 單張圖排 0.6\textwidth（≈ 250 pt），畫布 FIG_W 印出約 1:1
CR = (0.85, 0.10, 0.10)                   # 磁矩：紅（同圖 3.1）
BEAD = "#d9d2c5"                          # 磁珠：淡褐灰
FIG_W = 3.4                               # in
XL, XR, YB, YT = -1.45, 1.75, -1.05, 1.45 # 畫框
RB = 0.62                                 # 磁珠半徑
ANG = np.deg2rad(55)                      # 斜方向（與水平夾角）
LM = 0.95                                 # m 箭頭總長（自球心起，疊於 b 之上，較短）
LB = 1.45                                 # b 箭頭長度（自球心起，較長，尖端露出於 m 之外）


def main():
    h = FIG_W * (YT - YB) / (XR - XL)
    fig = plt.figure(figsize=(FIG_W, h))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_aspect("equal")
    ax.axis("off")
    ax.set_xlim(XL, XR)
    ax.set_ylim(YB, YT)

    u = np.array([np.cos(ANG), np.sin(ANG)])          # 磁場／磁矩方向
    n = np.array([np.sin(ANG), -np.cos(ANG)])         # 垂直方向（指向右下）

    # 磁珠
    ax.add_patch(Circle((0, 0), RB, facecolor=BEAD, edgecolor="black", lw=1.4, zorder=1))
    # [MODIFIED 2026-12-08 使用者指定] m 與 b 兩箭頭疊在同一條線上（皆自球心沿 u）：
    #   b 較長（黑，在下層），m 較短（紅，在上層），兩箭頭尖端皆可見；磁珠標完整型號
    for L, col, lab, lw, z in ((LB, "black", r"$\mathbf{b}$", 2.2, 2), (LM, CR, r"$\mathbf{m}$", 2.6, 3)):
        tip = L * u
        ax.add_patch(FancyArrowPatch((0, 0), tuple(tip), arrowstyle="-|>", mutation_scale=18,
                                     lw=lw, color=col, shrinkA=0, shrinkB=0, zorder=z))
        ax.text(tip[0] + 0.10 * n[0], tip[1] + 0.10 * n[1], lab, ha="left", va="center",
                fontsize=FS + 2, color=col)
    ax.add_patch(Circle((0, 0), 0.045, facecolor=CR, edgecolor="none", zorder=4))
    # 磁珠型號（完整名稱）
    ax.text(0, -RB - 0.12, "Dynabeads M-450 Epoxy", ha="center", va="top", fontsize=FS)

    stem = OUT / "fig3-2-2_bead_moment"
    fig.savefig(stem.with_suffix(".pdf"))
    fig.savefig(stem.with_suffix(".png"), dpi=400)
    plt.close(fig)
    print("saved", stem)


if __name__ == "__main__":
    main()
