# fig3_3_3_hist_combine.py  [ADDED 2026-12-14 thesis user] combine the two histograms of Sec. 3.3 side by side
#   Inputs : thesis/figures/ch3/ch3-2/fig3-3-3_hist_eff.png, fig3-3-3_hist_iso.png (plot_scripts/Matlab/ch3-3/fig3_3_3_hist.m)
#   Output : thesis/figures/ch3/ch3-2/fig3-3-3_hist_eff_iso.png  -- each panel cropped to its ink (common top/bottom),
#            gap = 3.3 mm when printed at \textwidth (~150 mm), labels (a) (b) in Times New Roman centred under the
#            AXES BOX of each panel (not under the panel ink; the y titles would shift them left -- user 2026-12-14).
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FIG = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'figures', 'ch3', 'ch3-2'))
GAPFRAC = 0.022             # 3.3 mm / 150 mm
LABH, FONTSZ = 200, 120     # label band height and font size [px]
AXPOS = [0.215, 0.175, 0.700, 0.725]   # axes position in fig3_3_3_hist.m (normalised)
# [2026-12-22 user] optional suffix argument, e.g. '_eighteen' -> fig3-3-3_hist_{eff,iso}_eighteen.png -> ..._eff_iso_eighteen.png
SUF = sys.argv[1] if len(sys.argv) > 1 else ''


def ink(im):
    a = np.asarray(im.convert('L'))
    ys, xs = np.where(a < 250)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


A0 = Image.open(os.path.join(FIG, f'fig3-3-3_hist_eff{SUF}.png')).convert('RGB')
B0 = Image.open(os.path.join(FIG, f'fig3-3-3_hist_iso{SUF}.png')).convert('RGB')
ba, bb = ink(A0), ink(B0)
top, bot = min(ba[1], bb[1]), max(ba[3], bb[3])
A = A0.crop((ba[0], top, ba[2], bot))
B = B0.crop((bb[0], top, bb[2], bot))
gap = int(round(GAPFRAC * (A.width + B.width) / (1 - GAPFRAC)))
C = Image.new('RGB', (A.width + gap + B.width, A.height + LABH), 'white')
C.paste(A, (0, 0))
C.paste(B, (A.width + gap, 0))
d = ImageDraw.Draw(C)
f = ImageFont.truetype('C:/Windows/Fonts/times.ttf', FONTSZ)
boxc = (AXPOS[0] + AXPOS[2] / 2) * A0.width            # axes-box centre in the original panel [px]
for x0, crop_left, t in [(0, ba[0], '(a)'), (A.width + gap, bb[0], '(b)')]:
    xc = x0 + boxc - crop_left
    d.text((xc - d.textlength(t, font=f) / 2, A.height + 40), t, fill='black', font=f)
out = os.path.join(FIG, f'fig3-3-3_hist_eff_iso{SUF}.png')
C.save(out, dpi=(150, 150))
print('wrote', out, C.size, 'gap', gap)
