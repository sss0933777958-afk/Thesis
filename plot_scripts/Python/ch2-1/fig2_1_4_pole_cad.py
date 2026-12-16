# -*- coding: utf-8 -*-
"""
fig2_1_4_pole_cad.py -- 四種單極 CAD 截圖（2026-11-29 由六種改為四種），直接於原圖上標註 Pole / Block / Coil。

輸入：plot_scripts/Python/ch2-1/src_png/<name>.PNG（SolidWorks 原始截圖備份，1316 x 883，不修改）
輸出：figures/ch2/ch2-1/<name>.PNG（覆寫為已標註版本；原圖大小、背景不變，使用者指定 2026-11-21）
標註：英文標籤（Times New Roman，紅字比照圖 2.4），黑色箭頭。

執行：python -I plot_scripts/Python/ch2-1/fig2_1_4_pole_cad.py   （於 thesis/ 下）
"""
import os
import numpy as np
from PIL import Image
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
THESIS = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SRCDIR = os.path.join(HERE, "src_png")
FIGDIR = os.path.join(THESIS, "figures", "ch3", "ch3-1")   # 2026-12-11 figures 夾重整後之路徑

TEXT_COLOR = (0.80, 0.0, 0.0)    # 紅字（比照圖 2.4 之 P1…P6 標籤）
ARROW_COLOR = "black"
DPI = 100
FONT_PX = 40                     # 字高（原圖像素）

# 各模型：檔名（不含 .PNG）、標註目標點（原圖像素 x, y）
MODELS = [
    ("cylinder_half_sharp_tip.STEP", {"pole": (600, 470), "block": (655, 370), "coil": (770, 280)}),
    ("cylinder_sharp_tip",           {"pole": (650, 550), "block": (680, 465), "coil": (790, 370),
                                      "core": (840, 318)}),
    ("Flat_pole_block",              {"pole": (580, 520), "block": (620, 420), "coil": (695, 340)}),
    ("Step_pole_block",              {"pole": (665, 550), "block": (720, 455), "coil": (795, 390)}),   # 新截圖（3 mm 台階，2026-11-29）
    ("Slant_pole_block",             {"pole": (600, 620), "block": (700, 450), "coil": (800, 330)}),   # 45° 斜刀刃平板，取代 (c)（2026-12-02）
]
LABELS = {"pole": "Pole", "block": "Block", "coil": "Coil", "core": "Core"}
OFFSET = {"pole": (90, 110), "block": (-170, -70), "coil": (-150, -85), "core": (115, -55)}   # 標籤相對目標點之位移
EDGE_KEYS = ("pole", "coil")   # 這兩者之箭頭剛好指到物件邊緣即止（使用者指定 2026-11-21）


def object_mask(a):
    """非背景像素：SolidWorks 漸層背景 = 淺色、低彩度、且與影像邊界相連。"""
    from scipy import ndimage
    bg = (a.min(axis=2) > 185) & ((a.max(axis=2) - a.min(axis=2)) < 40)
    lab, _ = ndimage.label(bg)
    border = set(np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])) - {0}
    return ~np.isin(lab, list(border))


def first_hit(obj, p0, p1):
    """由 p0（標籤）沿直線走向 p1（目標點），回傳第一個落在物件上之點。"""
    n = int(np.hypot(p1[0] - p0[0], p1[1] - p0[1])) + 1
    for t in np.linspace(0, 1, n):
        x = p0[0] + t * (p1[0] - p0[0]); y = p0[1] + t * (p1[1] - p0[1])
        if obj[int(round(y)), int(round(x))]:
            return x, y
    return p1


def main():
    for name, pts in MODELS:
        a = np.asarray(Image.open(os.path.join(SRCDIR, name + ".PNG")).convert("RGB"))
        h, w = a.shape[:2]
        fig = plt.figure(figsize=(w / DPI, h / DPI), dpi=DPI)
        ax = fig.add_axes([0, 0, 1, 1])
        ax.imshow(a, interpolation="none")
        ax.set_xlim(-0.5, w - 0.5); ax.set_ylim(h - 0.5, -0.5); ax.axis("off")
        obj = object_mask(a)
        for key, (px, py) in pts.items():
            dx, dy = OFFSET[key]
            lx, ly = px + dx, py + dy                     # 標籤位置（相對原目標點）
            if key in EDGE_KEYS:                          # 箭頭尖端停在物件邊緣
                px, py = first_hit(obj, (lx, ly), (px, py))
            ax.annotate(LABELS[key], xy=(px, py), xytext=(lx, ly),
                        family="Times New Roman", fontsize=FONT_PX * 72 / DPI,
                        color=TEXT_COLOR, ha="center", va="center",
                        arrowprops=dict(arrowstyle="-|>", color=ARROW_COLOR, lw=2.0,
                                        shrinkA=8, shrinkB=0, mutation_scale=22))
        out = os.path.join(FIGDIR, name + ".PNG")
        fig.savefig(out, dpi=DPI)
        plt.close(fig)
        print("saved", out, Image.open(out).size)


if __name__ == "__main__":
    main()


# ---- 組合圖：2 列 x 2 欄（2026-11-29 改為四種，原 2 x 3 見 git 歷史）-------------------------
# 第一列（圓柱錐狀）：(a) cylinder_sharp_tip、(b) cylinder_half_sharp_tip
# 第二列（平板狀）  ：(c) Slant_pole_block（45° 斜刀刃，2026-12-02 取代 Flat_pole_block）、(d) Flat_pole_block（平板，2026-12-02 取代 Step_pole_block）
# 各圖以共同視窗 600 x 480 px 裁切（中心 = 模型與標籤之外框中心），圖間留白 GAP px
LAYOUT = [["cylinder_sharp_tip", "cylinder_half_sharp_tip.STEP"],
          ["Slant_pole_block", "Flat_pole_block"]]
# [MODIFIED 2026-12-07 user] 全論文並排子圖間距：版面寬 1.0\textwidth 時左右留白 3.3 mm、上下 5.4 mm
#   GAPX = 3.3 × 1200 / (146.9 − 3.3) ≈ 28 px（原 GAP 12）；上下維持 12 px（量測約 5.4 mm）
# [MODIFIED 2026-12-15 user] 子圖大小比照圖 3.2 之座標框（寬 54.2 mm）：子圖寬 = \FigBox（52.4 mm），整圖寬 0.748\textwidth × \FigBox/542，
#   GAPX / GAPY / TAG 依此縮放比重算，使左右留白 3.3 mm、上下 5.4 mm、標號字高與內文同
CROP_W, CROP_H, GAPX, GAPY = 600, 480, 38, 43
TAG_H, TAG_PX = 70, 48   # 標號字高 ≈ 12 pt（與其他合併圖之 (a)(b) 同；2026-12-15）     # 子圖下方 (a)–(d) 標號列高度與字高（整圖放滿版面寬時約 12 pt，與內文同）
TAG_FONT = "C:/Windows/Fonts/times.ttf"
ANNOTATE_ONLY = "cylinder_sharp_tip"   # 只有 (1,1) 標註箭頭與說明，其餘用原始截圖（使用者指定 2026-11-21）


def content_box(name, pts, a):
    obj = object_mask(a)
    ys, xs = np.where(obj)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    for key, (px, py) in pts.items():
        lx, ly = px + OFFSET[key][0], py + OFFSET[key][1]
        x0 = min(x0, lx - 55); x1 = max(x1, lx + 55); y0 = min(y0, ly - 25); y1 = max(y1, ly + 25)
    return x0, x1, y0, y1


def model_diag(name):
    a = np.asarray(Image.open(os.path.join(SRCDIR, name + ".PNG")).convert("RGB"))
    ys, xs = np.where(object_mask(a))
    return np.hypot(xs.max() - xs.min(), ys.max() - ys.min())


def compose():
    pts = dict(MODELS)
    rows = len(LAYOUT); cols = len(LAYOUT[0])
    # 各截圖之模型大小不一（如 (d) 截圖縮得較小）：依模型外框對角線縮放至四張之中位數（使用者指定 2026-12-02）
    diag = {n: model_diag(n) for row in LAYOUT for n in row}
    target = float(np.median(list(diag.values())))
    CELL_H = CROP_H + TAG_H
    W = cols * CROP_W + (cols - 1) * GAPX; H = rows * CELL_H + (rows - 1) * GAPY
    from PIL import ImageDraw, ImageFont
    font = ImageFont.truetype(TAG_FONT, TAG_PX)
    canvas = Image.new("RGB", (W, H), "white")
    for r, row in enumerate(LAYOUT):
        for c, name in enumerate(row):
            s = target / diag[name]
            s = 1.0 if abs(s - 1) < 0.05 else s                       # 差 < 5 % 者不縮放
            srcim = Image.open(os.path.join(SRCDIR, name + ".PNG")).convert("RGB")
            ann = Image.open(os.path.join(FIGDIR if name == ANNOTATE_ONLY else SRCDIR,
                                          name + ".PNG")).convert("RGB")
            if s != 1.0:
                size = (int(round(srcim.width * s)), int(round(srcim.height * s)))
                srcim = srcim.resize(size, Image.LANCZOS); ann = ann.resize(size, Image.LANCZOS)
                print("  %s scaled x%.3f" % (name, s))
            src = np.asarray(srcim)
            x0, x1, y0, y1 = content_box(name, {k: (v[0] * s, v[1] * s) for k, v in pts[name].items()}, src)
            l = int(round(min(max((x0 + x1) / 2 - CROP_W / 2, 0), ann.width - CROP_W)))
            t = int(round(min(max((y0 + y1) / 2 - CROP_H / 2, 0), ann.height - CROP_H)))
            X, Y = c * (CROP_W + GAPX), r * (CELL_H + GAPY)
            canvas.paste(ann.crop((l, t, l + CROP_W, t + CROP_H)), (X, Y))
            tag = "(%s)" % "abcd"[r * cols + c]
            ImageDraw.Draw(canvas).text((X + CROP_W / 2, Y + CROP_H + TAG_H / 2), tag,
                                        font=font, fill="black", anchor="mm")
    out = os.path.join(FIGDIR, "fig2-1-4_pole_cad")
    canvas.save(out + ".png", dpi=(300, 300))
    canvas.save(out + ".pdf", resolution=300)
    print("saved", out, canvas.size)


if __name__ == "__main__":
    compose()
