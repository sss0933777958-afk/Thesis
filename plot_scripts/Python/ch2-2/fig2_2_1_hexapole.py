# -*- coding: utf-8 -*-
"""
fig2_2_1_hexapole.py -- 圖 2.10 六極電磁致動器設計之三張子圖（2026-12-04 重做：標註字體改 Times New Roman）。

輸入（原始圖，不修改）：plot_scripts/Python/ch2-2/src_png/
    hexapole_poles_3d.png  (a) MATLAB 三維磁極尖端配置圖（無標註）
    hexapole_top.png       (b) SolidWorks 上視圖
    hexapole_side.png      (c) SolidWorks 側視圖
輸出：figures/ch2/ch2-2/fig2-2-1_long_poles / _long_view1 / _long_view2 (.pdf/.png)，檔名沿用，chapter02.tex 不需改。
標註：Times New Roman（thesis 規則 4）；磁極編號 P1–P6 紅色粗體（比照圖 2.4 之紅字），座標軸 x_a, y_a, z_a 藍色斜體，
      Coil / Yoke 紅字加黑色箭頭（比照圖 2.4）。

執行：python -I plot_scripts/Python/ch2-2/fig2_2_1_hexapole.py   （於 thesis/ 下）
"""
import os
import numpy as np
from PIL import Image
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

plt.rcParams.update({
    "font.family": "Times New Roman",
    "mathtext.fontset": "custom",        # 數學字改用 Times New Roman（thesis 規則 4）
    "mathtext.rm": "Times New Roman",
    "mathtext.it": "Times New Roman:italic",
    "mathtext.bf": "Times New Roman:bold",
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

HERE = os.path.dirname(os.path.abspath(__file__))
THESIS = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SRC = os.path.join(HERE, "src_png")
OUT = os.path.join(THESIS, "figures", "ch2", "ch2-2")

RED = (0.85, 0.0, 0.0)          # 磁極編號（比照圖 2.4 紅字）
BLUE = (0.16, 0.38, 0.80)       # 座標軸標註（與圖中藍色箭頭同色系）
DPI = 100


def canvas(img, pad):
    """將原圖貼到加白邊之畫布上；pad = (left, top, right, bottom) [px]。回傳 fig, ax 與原圖於畫布中之偏移。"""
    h, w = img.shape[:2]
    L, T, R, B = pad
    W, H = w + L + R, h + T + B
    fig = plt.figure(figsize=(W / DPI, H / DPI), dpi=DPI)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.imshow(img, extent=(L - 0.5, L + w - 0.5, T + h - 0.5, T - 0.5), interpolation="none")
    ax.set_xlim(-0.5, W - 0.5); ax.set_ylim(H - 0.5, -0.5); ax.axis("off")
    return fig, ax, (L, T)


def save(fig, name, crop=None):
    stem = os.path.join(OUT, name)
    fig.savefig(stem + ".pdf"); fig.savefig(stem + ".png", dpi=DPI * 1.5)
    plt.close(fig)
    print("saved", stem)


# ---------------------------------------------------------------- (a) 三維磁極配置
def panel_a():
    img = np.asarray(Image.open(os.path.join(SRC, "hexapole_poles_3d.png")).convert("RGB"))
    fig, ax, (ox, oy) = canvas(img, (190, 20, 20, 260))
    P = lambda x, y: (x + ox, y + oy)                     # 原圖座標 -> 畫布座标
    FSP = 84                                              # 磁極編號字級 [pt]
    poles = {"P1": (1300, 1330), "P2": (745, 205), "P3": (1300, 860), "P4": (560, 610),
             "P5": (1450, 410), "P6": (330, 1010)}        # 標籤中心（原圖像素），貼近各磁極尖端外側
    for k, (x, y) in poles.items():
        ax.text(*P(x, y), k, color=RED, fontsize=FSP, fontweight="bold", ha="center", va="center")
    FSA = 84
    axes_lbl = {r"$z_a$": (1135, 595), r"$y_a$": (1085, 790), r"$x_a$": (900, 960)}
    for k, (x, y) in axes_lbl.items():
        ax.text(*P(x, y), k, color=BLUE, fontsize=FSA, ha="center", va="center")
    FSL = 84                                              # 軸標題（Times，x/y/z 斜體）
    ax.text(*P(-75, 640), r"$z$ (mm)", fontsize=FSL, rotation=90, ha="center", va="center")
    ax.text(*P(140, 1545), r"$x$ (mm)", fontsize=FSL, rotation=-47, ha="center", va="center")
    ax.text(*P(1330, 1695), r"$y$ (mm)", fontsize=FSL, rotation=10, ha="center", va="center")
    save(fig, "fig2-2-1_long_poles")


# ---------------------------------------------------------------- (b) 上視圖
def panel_b():
    img = np.asarray(Image.open(os.path.join(SRC, "hexapole_top.png")).convert("RGB"))
    CX, CY, ROUT = 695.5, 480.0, 256.0                    # 軛鐵圓環中心與外半徑（原圖像素，量測自 src）
    M = 30                                                # 裁切邊距
    x0, x1 = int(CX - ROUT - 70 - M), int(CX + ROUT + 40 + M)   # 左右含突出之線圈座
    y0, y1 = int(CY - ROUT - 30 - M), int(CY + ROUT + 30 + M)
    img = img[y0:y1, x0:x1]
    fig, ax, (ox, oy) = canvas(img, (0, 0, 0, 0))
    cx, cy = CX - x0, CY - y0
    # 標籤位置依使用者於輸出 PNG（1.5 倍）上圈選之位置（2026-12-04），換算為畫布座標
    lbl = {"P1": (758, 405), "P5": (536, 274), "P3": (340, 356),
           "P2": (365, 537), "P6": (500, 715), "P4": (695, 578)}   # 於圈選處微調，避免壓到線圈座
    for k, (xd, yd) in lbl.items():
        ax.text(xd / 1.5, yd / 1.5, k, color=RED, fontsize=36, fontweight="bold", ha="center", va="center")
    save(fig, "fig2-2-1_long_view1")


# ---------------------------------------------------------------- (c) 側視圖
def panel_c():
    img = np.asarray(Image.open(os.path.join(SRC, "hexapole_side.png")).convert("RGB"))
    x0, x1, y0, y1 = 300, 1060, 285, 565                  # 裁切（含三組線圈、軛鐵與磁極）
    img = img[y0:y1, x0:x1]
    fig, ax, (ox, oy) = canvas(img, (0, 0, 0, 0))
    Q = lambda x, y: (x - x0, y - y0)
    kw = dict(color=RED, fontsize=36, fontweight="bold", ha="center", va="center")
    arr = dict(arrowstyle="-|>", color="black", lw=2.2, shrinkA=6, shrinkB=0, mutation_scale=16)
    tc = Q(522, 478)                                      # "Coil"：箭頭指向左側線圈（軛鐵上、下兩段）之右緣
    ax.annotate("Coil", xy=Q(452, 392), xytext=tc, arrowprops=arr, **kw)
    ax.annotate("", xy=Q(452, 455), xytext=(tc[0] - 38, tc[1] - 4), arrowprops=arr)
    ax.text(*Q(806, 494), "Yoke", **kw)
    ax.annotate("", xy=Q(855, 432), xytext=Q(827, 466), arrowprops=dict(arr, shrinkA=0))   # 由文字右上方斜向右上指向軛鐵下緣（使用者以藍線指定 2026-12-04）
    save(fig, "fig2-2-1_long_view2")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    panel_a(); panel_b(); panel_c()


# ================================================================ 圖 2.11：P2 激發之磁通箭頭圖（上視、放大）
# 輸入：src_png/flux_arrows_merged.png（FEM_sim Paper_figures/paper_fig/Section2_A/ 之 MATLAB 輸出，無軸標題與磁極編號）
# 輸出：figures/ch2/ch2-2/fig2-2-2_flux_top (.pdf/.png)（檔名沿用；tex 以 trim 分割左右兩圖，見下方 TRIM 說明）
# 標註：Times New Roman（thesis 規則 4）；P1–P6 紅色粗體，軸標題 x (mm)／y (mm)（x、y 斜體），
#       色條標題由原圖之 |B| (mT) 改為 ‖b‖ (mT)（使用者指定 2026-12-04）
def fig_flux_top():
    a = np.asarray(Image.open(os.path.join(SRC, "flux_arrows_merged.png")).convert("RGB")).copy()
    a[300:490, 2072:] = 255                              # 蓋掉原色條標題 |B| (mT)
    SPLIT, GAP = 1010, 120                               # 於兩圖之間插入空白，放右圖之 y 軸標題
    h = a.shape[0]
    img = np.concatenate([a[:, :SPLIT], np.full((h, GAP, 3), 255, np.uint8), a[:, SPLIT:]], axis=1)
    L, T, R, B = 120, 10, 70, 110
    fig, ax, (ox, oy) = canvas(img, (L, T, R, B))
    P = lambda x, y: (x + L + (GAP if x >= SPLIT else 0), y + T)   # 原圖座標 -> 畫布座標
    FSP, FSL = 44, 44
    poles = {"P3": (300, 72), "P5": (768, 72), "P2": (142, 394), "P1": (927, 394),
             "P6": (300, 716), "P4": (768, 716)}
    for k, (x, y) in poles.items():
        ax.text(*P(x, y), k, color=RED, fontsize=FSP, fontweight="bold", ha="center", va="center")
    ax.text(*P(535, 900), r"$x$ (mm)", fontsize=FSL, ha="center", va="center")
    ax.text(*P(-75, 394), r"$y$ (mm)", fontsize=FSL, rotation=90, ha="center", va="center")
    ax.text(*P(1537, 900), r"$x$ (mm)", fontsize=FSL, ha="center", va="center")
    ax.text(SPLIT + L + GAP // 2 + 42, 394 + T, r"$y$ (mm)", fontsize=FSL, rotation=90, ha="center", va="center")   # 右圖之 y 軸標題，須位於切割線右側
    ax.text(*P(2120, 394), r"$\Vert\mathbf{b}\Vert$ (mT)", fontsize=FSL, rotation=90, ha="center", va="center")
    W = img.shape[1] + L + R
    print("fig2-2-2 split column (canvas px) =", SPLIT + L + GAP // 2, "of", W)
    save(fig, "fig2-2-2_flux_top")


if __name__ == "__main__":
    fig_flux_top()


# ================================================================ 圖 2.12(a)：P2 激發之三維磁通箭頭圖（磁極內 + 球形工作空間）
# 輸入：src_png/flux_arrows_3d_merged.png（FEM_sim Paper_figures/paper_fig/Section2_A/，由 paper_fig_plot/plot/plot_flux_arrows_3d_merged.m 輸出，無軸標題）
# 輸出：figures/ch2/ch2-2/fig2-2-3_flux_3d (.pdf/.png)（檔名沿用）
# 標註：軸標題比照圖 2.10(a)，Times New Roman、x/y/z 斜體、(mm) 正體（使用者指定 2026-12-04）；色條與刻度維持 MATLAB 原樣
# tex 以 trim 裁去右側色條（色條由 (b) 共用），裁切量由本函式印出
def fig_flux_3d():
    img = np.asarray(Image.open(os.path.join(SRC, "flux_arrows_3d_merged.png")).convert("RGB"))
    L, T, R, B = 95, 5, 5, 125
    fig, ax, (ox, oy) = canvas(img, (L, T, R, B))
    P = lambda x, y: (x + ox, y + oy)
    FSL = 44
    ax.text(*P(-48, 340), r"$z$ (mm)", fontsize=FSL, rotation=90, ha="center", va="center")
    ax.text(*P(100, 800), r"$x$ (mm)", fontsize=FSL, rotation=-42, ha="center", va="center")
    ax.text(*P(645, 878), r"$y$ (mm)", fontsize=FSL, rotation=11, ha="center", va="center")
    W = img.shape[1] + L + R
    CUT = 880                                               # 原圖中色條左側之空白欄（x 像素）
    print("fig2-2-3 colorbar trim (pt) = %.1f of %.1f" % ((W - (CUT + L)) / DPI * 72, W / DPI * 72))
    save(fig, "fig2-2-3_flux_3d")


if __name__ == "__main__":
    fig_flux_3d()


# ================================================================ 圖 2.12：(a) P2 磁極內磁通量匯聚與尖端射出 | (b) 磁極尖端及球形工作空間（共用色條）
# 輸入：src_png/p2_charge_merged.png（FEM_sim paper_fig/Section2_C/，plot_p2_charge_merged.m 輸出，105 dpi；取其右側 3D 圖，去色條）
#       src_png/flux_arrows_3d_merged.png（同 fig_flux_3d，100 dpi；保留色條作為共用色條）
# 輸出：figures/ch2/ch2-2/fig2-2-3_p2_flux_3d (.pdf/.png)；tex 以 trim 於兩圖間之空白處分割為 (a)(b)，分割位置由本函式印出
# 標註：Times New Roman（使用者指定 2026-12-04）：Φ 紅色、q 黑色斜體、軸標題 x/y/z (mm)、色條標題 ‖b‖ (mT)；刻度數字維持 MATLAB 原樣
def fig_p2_flux_3d():
    A0 = np.asarray(Image.open(os.path.join(SRC, "p2_charge_merged.png")).convert("RGB")).copy()
    # 去除 (a) 之刻度線（使用者指定 2026-12-04）：將立方框外側之刻度短線塗白（框線位置量測自原圖）
    yy, xx = np.mgrid[0:A0.shape[0], 0:A0.shape[1]]
    A0[:, 830:876] = 255                                                       # 左側垂直框線（x = 876–879）外
    for y in (186, 389, 390, 593): A0[y, 880] = 255                            # 框線內側殘留之刻度像素
    A0[(yy >= 645) & (yy <= 915) & (xx >= 830) & (xx < 925 + (yy - 700) * 1.1 - 1)] = 255   # 左下斜框線外
    A0[(xx >= 1140) & (xx <= 1565) & (yy > 903 - (xx - 1170) * 0.197 + 1)] = 255           # 下方框線外
    A = Image.fromarray(A0).crop((830, 0, 1572, A0.shape[0]))  # 右側 3D 圖（不含色條）
    s = 100 / 105                                             # 105 dpi -> 100 dpi，使刻度字級與 (b) 一致
    A = np.asarray(A.resize((round(A.size[0] * s), round(A.size[1] * s)), Image.LANCZOS))
    Bi = np.asarray(Image.open(os.path.join(SRC, "flux_arrows_3d_merged.png")).convert("RGB")).copy()
    Bi[200:650, 1066:] = 255                                  # 蓋掉 MATLAB 色條標題，改以 Times 重寫
    hA, wA = A.shape[:2]; hB, wB = Bi.shape[:2]
    T, Bt, GAP, Lb = 10, 100, 40, 95                          # GAP 為分割處空白；Lb 為 (b) 之 z 軸標題空間
    H = max(hA, hB) + T + Bt
    W = 10 + wA + GAP + Lb + wB + 25
    img = np.full((H, W, 3), 255, np.uint8)
    yA = T + (hB - hA) // 2 + 20                              # (a) 與 (b) 之立方框大致對齊
    img[yA:yA + hA, 10:10 + wA] = A
    xB = 10 + wA + GAP + Lb
    img[T:T + hB, xB:xB + wB] = Bi
    fig, ax, _ = canvas(img, (0, 0, 0, 0))
    a = lambda x, y: (10 + (x - 830) * s, yA + y * s)          # p2_charge_merged 原圖座標 -> 畫布
    b = lambda x, y: (xB + x, T + y)                           # flux_arrows_3d_merged 原圖座標 -> 畫布
    # (a) 磁荷點、Φ、q（位置取自原 thesis 圖之標註）
    ax.add_patch(matplotlib.patches.Circle(a(1316, 667), 17, facecolor=(1.0, 0.25, 0.8), edgecolor="black", lw=3, zorder=5))
    ax.text(*a(1334, 258), "Φ", color=RED, fontsize=60, fontweight="bold", ha="center", va="center")   # Φ 粗體（使用者指定）
    ax.text(*a(1146, 690), "q", color="black", fontsize=60, fontweight="bold", fontstyle="italic", ha="center", va="center")  # q 粗斜體
    # (b) 軸標題與色條標題
    FSL = 44
    ax.text(*b(-48, 340), r"$z$ (mm)", fontsize=FSL, rotation=90, ha="center", va="center")
    ax.text(*b(100, 800), r"$x$ (mm)", fontsize=FSL, rotation=-42, ha="center", va="center")
    ax.text(*b(645, 878), r"$y$ (mm)", fontsize=FSL, rotation=11, ha="center", va="center")
    ax.text(*b(1108, 425), r"$\Vert\mathbf{b}\Vert$ (mT)", fontsize=FSL, rotation=90, ha="center", va="center")
    split = 10 + wA + GAP // 2
    print("fig2-2-3_p2_flux_3d: split at %.1f pt of %.1f pt (H %.1f pt)" % (split / DPI * 72, W / DPI * 72, H / DPI * 72))
    save(fig, "fig2-2-3_p2_flux_3d")


if __name__ == "__main__":
    import matplotlib.patches
    fig_p2_flux_3d()
