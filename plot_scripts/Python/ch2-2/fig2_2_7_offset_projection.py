# 說明用示意圖：下層磁荷偏移（式 (2.58) ℓ̂ᵍₐRÊ）之水平徑向／切向投影（P1、P3、P6）與 P3 鉛直截面。偏移箭頭放大 3 倍。
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, Arc

plt.rcParams['font.family'] = ['Microsoft JhengHei']
plt.rcParams['axes.unicode_minus'] = False

ell = 868.66
hproj = ell * np.sqrt(2/3)      # horizontal distance of ideal charge from centre (709 um)
vproj = -ell / np.sqrt(3)       # vertical (-501 um)
poles = {'P1': (0, (91.43, -0.21, 109.06)),
         'P3': (120, (-48.40, 82.49, 107.67)),
         'P6': (240, (-48.15, -83.30, 107.88))}
S = 3.0   # offset arrows magnified for visibility

def arrow(ax, p, q, color, lw=2.2, ls='-', z=3):
    ax.add_patch(FancyArrowPatch(p, q, arrowstyle='-|>', mutation_scale=16,
                                 color=color, lw=lw, linestyle=ls, zorder=z))

fig, axs = plt.subplots(1, 2, figsize=(15, 7.2))

# ---------------- (a) top view ----------------
ax = axs[0]
ax.plot(0, 0, 'k+', ms=14, mew=2)
ax.text(25, -60, '工作空間中心', fontsize=11)
for name, (az, off) in poles.items():
    a = np.deg2rad(az)
    r = np.array([np.cos(a), np.sin(a)])
    ax.plot([0, 1150*r[0]], [0, 1150*r[1]], 'k--', lw=1)
    c = hproj * r
    ax.plot(*c, 'o', color='tab:blue', ms=9, zorder=4)
    ax.text(*(1190*r), name, fontsize=15, ha='center', va='center', weight='bold')
    o = np.array(off[:2]) * S
    arrow(ax, c, c + o, 'tab:red', lw=2.6)

# P3 decomposition
a = np.deg2rad(120); r3 = np.array([np.cos(a), np.sin(a)])
c3 = hproj * r3
ox, oy = -48.40*S, 82.49*S
arrow(ax, c3, c3 + [ox, 0], 'gray', lw=1.8)
arrow(ax, c3 + [ox, 0], c3 + [ox, oy], 'gray', lw=1.8)
ax.text(c3[0] + ox/2, c3[1] - 110, 'x 分量 -48.40', color='dimgray', ha='center', fontsize=11)
ax.text(c3[0] + ox - 20, c3[1] + oy/2, 'y 分量\n+82.49', color='dimgray', ha='right', va='center', fontsize=11)
ax.text(c3[0] + 60, c3[1] + 400, '徑向分量 = 沿虛線向外 95.64\n切向分量 = 0.67（接近 0）', color='tab:red',
        fontsize=11, ha='left')
ax.text(*(hproj*np.array([1, 0]) + [-40, -260]), '徑向 91.43 (= x 分量)\n切向 -0.21 (= y 分量)', color='tab:red', fontsize=11)
ax.text(*(hproj*np.array([np.cos(np.deg2rad(240)), np.sin(np.deg2rad(240))]) + [60, -60]),
        '徑向 96.21\n切向 -0.05', color='tab:red', fontsize=11)

# tangential directions (horizontal, perpendicular to each pole azimuth): green lines through the charge
for name, (az, off) in poles.items():
    a = np.deg2rad(az)
    r = np.array([np.cos(a), np.sin(a)])
    t = np.array([-np.sin(a), np.cos(a)])        # +90 deg from radial
    c = hproj * r
    ax.plot([c[0] - 230*t[0], c[0] + 230*t[0]], [c[1] - 230*t[1], c[1] + 230*t[1]],
            color='tab:green', lw=1.6, ls='-.', zorder=2)
    # right-angle mark between radial (dashed) and tangential (green) lines
    k = 28
    ax.plot([c[0] + k*r[0], c[0] + k*r[0] + k*t[0], c[0] + k*t[0]],
            [c[1] + k*r[1], c[1] + k*r[1] + k*t[1], c[1] + k*t[1]], color='tab:green', lw=1)
a = np.deg2rad(120); t3 = np.array([-np.sin(a), np.cos(a)])
ax.text(hproj + 20, 240, '綠色點虛線 = 切向方向\n（水平且垂直於虛線）', color='tab:green', fontsize=11, ha='left', va='bottom')

ax.set_aspect('equal')
ax.set_xlim(-1000, 1250); ax.set_ylim(-1250, 1250)
ax.set_xlabel('x (µm)'); ax.set_ylabel('y (µm)')
ax.set_title('(a) 上視圖（只看水平 x、y）\n藍點 = 單參數磁荷之水平位置；紅箭頭 = 十八參數偏移之水平部分（放大 3 倍）', fontsize=12)
ax.grid(alpha=0.25)

# ---------------- (b) vertical section along P3 azimuth ----------------
ax = axs[1]
ax.axhline(0, color='lightgray', lw=1); ax.axvline(0, color='lightgray', lw=1)
ax.plot(0, 0, 'k+', ms=14, mew=2)
ax.plot([0, 1.25*hproj], [0, 1.25*vproj], 'k--', lw=1)
ax.text(1.25*hproj, 1.25*vproj - 40, 'y_a 軸（P3 軸線）\n與水平面夾 35.26°', ha='center', va='top', fontsize=11)
ax.add_patch(Arc((0, 0), 360, 360, theta1=-35.26, theta2=0, color='k'))
ax.text(200, -60, '35.26°', fontsize=11)
c = np.array([hproj, vproj])
ax.plot(*c, 'o', color='tab:blue', ms=9, zorder=4)
ax.text(c[0] - 30, c[1] - 30, '單參數磁荷', color='tab:blue', ha='right', va='top', fontsize=11)
d = np.array([95.64, 107.67]) * S
arrow(ax, c, c + [d[0], 0], 'gray', lw=1.8)
arrow(ax, c + [d[0], 0], c + d, 'gray', lw=1.8)
arrow(ax, c, c + d, 'tab:red', lw=2.6)
ax.plot(*(c + d), 'o', color='tab:red', ms=9, zorder=4)
ax.text(c[0] + d[0]/2, c[1] - 45, '徑向 95.64（向外）', color='dimgray', ha='center', va='top', fontsize=11)
ax.text(c[0] + d[0] + 20, c[1] + d[1]/2, '鉛直 z = 107.67\n（向上）', color='dimgray', va='center', fontsize=11)
ax.text(c[0] + d[0] - 30, c[1] + d[1] + 30, '十八參數磁荷', color='tab:red', ha='center', fontsize=11)
ax.set_aspect('equal')
ax.set_xlim(-100, 1200); ax.set_ylim(-850, 150)
ax.set_xlabel('沿 P3 方位之水平距離（µm，向外為正）'); ax.set_ylabel('z (µm)')
ax.set_title('(b) 沿 P3 方位（120°）之鉛直截面\n偏移 = 向外 + 向上（放大 3 倍）', fontsize=12)
ax.grid(alpha=0.25)

plt.tight_layout()
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'figures', 'ch2', 'ch2-2')
for ext in ('png', 'pdf'):
    plt.savefig(os.path.join(OUT, 'fig2-2-7_offset_projection.' + ext), dpi=300)

