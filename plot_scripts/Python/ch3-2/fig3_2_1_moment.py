# -*- coding: utf-8 -*-
"""fig3-2-1 原子磁矩之來源示意圖（§3.2）

  (a) spin   : 電子自旋產生之自旋磁矩 m_spin
  (b) orbital: 電子繞原子核之軌道運動產生之軌道磁矩 m_orbital

物理方向：電子帶負電，其磁矩與角動量反向。兩圖之旋轉方向皆取「由上往下看為順時針」
（前緣，即靠近讀者之橢圓下半部，朝左運動），故角動量朝下、磁矩朝上。

輸出：thesis/figures/ch3/ch3-2/fig3-2-1_{spin,orbital}.{pdf,png}
執行：python plot_scripts/Python/ch3-2/fig3_2_1_moment.py
"""
from pathlib import Path

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch
from matplotlib.path import Path as MplPath

plt.rcParams.update({
    "font.family": "Times New Roman",
    "mathtext.fontset": "custom",        # 數學字用 Times New Roman（CLAUDE.md 規則 4）
    "mathtext.rm": "Times New Roman",
    "mathtext.it": "Times New Roman:italic",
    "mathtext.bf": "Times New Roman:bold",
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

OUT = Path(__file__).resolve().parents[3] / "figures" / "ch3" / "ch3-2"
OUT.mkdir(parents=True, exist_ok=True)

FS = 10                                   # 字級：排入論文時放大約 1.47 倍，印出約 14.7 pt
# [MODIFIED 2026-12-08 使用者指定] 兩子圖改用相同畫框（對稱於旋轉軸），磁矩箭頭等長且頂端等高
XL = 1.75                                 # 畫框 x ∈ [-XL, XL]（旋轉軸置中）
YB, YT = -1.05, 1.75                      # 畫框 y 範圍（兩圖相同）
Y_TOP = 0.55                              # 電子（a）與原子核（b）頂端之高度，磁矩箭頭由此起畫
L_M = 1.05                                # 磁矩箭頭長度（兩圖相同）
FIG_W = 2.80                              # 畫布寬（in），並排時每張約 203 pt 寬 → 印出比例約 1:1
COLOR = {"+": "#f4c7c3", "-": "#c6d9f1"}  # 正電淡紅（原子核）、負電淡藍（電子）
CR = (0.85, 0.10, 0.10)                   # 磁矩箭頭用紅色（figure-style.md 規則 11）
CB = (0.05, 0.10, 0.95)                   # 電子運動箭頭用藍色（figure-style.md 規則 11）
ARROW = dict(arrowstyle="-|>", mutation_scale=16, lw=1.6, color="black")


def ellipse_arc(cx, cy, a, b, t0, t1, n=200):
    t = np.linspace(t0, t1, n)
    return cx + a * np.cos(t), cy + b * np.sin(t)


def moment_arrow(ax, x, y0, y1, label):
    ax.add_patch(FancyArrowPatch((x, y0), (x, y1), arrowstyle="-|>", mutation_scale=20,
                                 lw=2.4, color=CR, shrinkA=0, shrinkB=0, zorder=6))
    ax.text(x + 0.12, y1 - 0.05, label, ha="left", va="top", fontsize=FS, color=CR)


def new_ax():
    h = FIG_W * (YT - YB) / (2 * XL)
    fig = plt.figure(figsize=(FIG_W, h))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_aspect("equal")
    ax.axis("off")
    ax.set_xlim(-XL, XL)
    ax.set_ylim(YB, YT)
    return fig, ax


def finish(fig, ax, name):
    stem = OUT / f"fig3-2-1_{name}"
    fig.savefig(stem.with_suffix(".pdf"))
    fig.savefig(stem.with_suffix(".png"), dpi=400)
    plt.close(fig)
    print("saved", stem)


def draw_spin():
    fig, ax = new_ax()
    R = 0.55                                    # 電子半徑
    a, b = 1.25 * R / 0.55 * 0.55 + 0.25, 0.28  # 自旋環之橢圓半軸
    # 旋轉軸（虛線）
    ax.plot([0, 0], [-0.95, 1.05], ls=(0, (4, 3)), color="gray", lw=1.0, zorder=0)
    # 自旋環後半（被電子遮住）
    x, y = ellipse_arc(0, 0, a, b, 0, np.pi)
    ax.plot(x, y, color="black", lw=1.4, zorder=1)
    # 電子
    ax.add_patch(Circle((0, 0), R, facecolor=COLOR["-"], edgecolor="black", lw=1.2, zorder=2))
    ax.text(0, 0, r"$e^{-}$", ha="center", va="center", fontsize=FS, zorder=3)
    # 自旋環前半（朝左運動），箭頭畫在前緣中央
    x, y = ellipse_arc(0, 0, a, b, np.pi, 2 * np.pi)
    ax.plot(x, y, color="black", lw=1.4, zorder=4)
    # [MODIFIED 2026-12-08 使用者指定] 比照 (b)：自轉箭頭改為沿環之弧形、藍色 CB，箭身與箭頭分開畫（避免尖端異物）
    ts, tt = 1.72 * np.pi, 1.36 * np.pi          # 由右往左（前緣朝左運動）
    th = tt + 0.045 * np.pi                       # 箭頭底部
    xa, ya = ellipse_arc(0, 0, a, b, ts, th - 0.004 * np.pi, n=60)
    ax.plot(xa, ya, color=CB, lw=2.0, solid_capstyle="butt", zorder=5)
    ax.add_patch(FancyArrowPatch((a * np.cos(th), b * np.sin(th)), (a * np.cos(tt), b * np.sin(tt)),
                                 arrowstyle="-|>,head_length=0.6,head_width=0.3", mutation_scale=16,
                                 lw=0, color=CB, shrinkA=0, shrinkB=0, zorder=5))
    # 自旋磁矩
    moment_arrow(ax, 0, Y_TOP, Y_TOP + L_M, r"$\mathbf{m}_{\mathrm{spin}}$")
    finish(fig, ax, "spin")


def draw_orbital():
    fig, ax = new_ax()
    RN, RE = 0.55, 0.17                         # 原子核、電子半徑（[2026-12-08] RN 與 (a) 電子同為 0.55，使軌道與自旋環同高、磁矩箭頭等長等高）
    a, b = 1.35, 0.38                           # 軌道橢圓半軸（隨原子核放大而加寬）
    C = Y_TOP - RN                              # 原子核中心高度（使其頂端與 (a) 電子頂端等高）
    ax.plot([0, 0], [-0.95, 1.05], ls=(0, (4, 3)), color="gray", lw=1.0, zorder=0)
    # 軌道後半
    x, y = ellipse_arc(0, C, a, b, 0, np.pi)
    ax.plot(x, y, color="black", lw=1.2, zorder=1)
    # 原子核
    ax.add_patch(Circle((0, C), RN, facecolor=COLOR["+"], edgecolor="black", lw=1.2, zorder=2))
    ax.text(0, C, r"$+$", ha="center", va="center", fontsize=FS, zorder=3)
    # 軌道前半
    x, y = ellipse_arc(0, C, a, b, np.pi, 2 * np.pi)
    ax.plot(x, y, color="black", lw=1.2, zorder=3)
    # 電子（位於前緣右側），速度朝左
    # [MODIFIED 2026-12-08 使用者指定] 電子與標註右移；速度箭頭改為沿軌道之弧形、改用藍色 CB
    te = 1.84 * np.pi
    xe, ye = a * np.cos(te), C + b * np.sin(te)
    ax.add_patch(Circle((xe, ye), RE, facecolor=COLOR["-"], edgecolor="black", lw=1.2, zorder=5))
    ax.text(xe + RE + 0.02, ye - RE + 0.02, r"$e^{-}$", ha="left", va="top", fontsize=FS, zorder=5)
    # 弧形箭頭：自電子左緣沿軌道前緣往左，箭頭方向與軌道切線一致
    ts = te - (RE * 1.15) / a                   # 由電子邊緣起算（近似換算成參數角）
    tt = 1.57 * np.pi                           # 箭頭尖端停在旋轉軸右側，避免與虛線及軌道交會處重疊
    th = tt + 0.045 * np.pi                     # 箭頭底部位置（箭身畫到此處為止）
    # 箭身：沿軌道之弧線，止於箭頭底部，線端平頭（避免線寬突出箭頭尖端）
    xa, ya = ellipse_arc(0, C, a, b, ts, th - 0.004 * np.pi, n=60)
    ax.plot(xa, ya, color=CB, lw=2.0, solid_capstyle="butt", zorder=4)
    # 箭頭：由箭頭底部沿軌道切線指向尖端，只畫實心三角形（線寬 0）
    ax.add_patch(FancyArrowPatch((a * np.cos(th), C + b * np.sin(th)), (a * np.cos(tt), C + b * np.sin(tt)),
                                 arrowstyle="-|>,head_length=0.6,head_width=0.3", mutation_scale=16,
                                 lw=0, color=CB, shrinkA=0, shrinkB=0, zorder=4))
    # 軌道磁矩
    moment_arrow(ax, 0, Y_TOP, Y_TOP + L_M, r"$\mathbf{m}_{\mathrm{orbital}}$")
    finish(fig, ax, "orbital")


if __name__ == "__main__":
    draw_spin()
    draw_orbital()
