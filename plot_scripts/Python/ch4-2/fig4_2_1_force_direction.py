# fig4_2_1_force_direction.py  [ADDED 2026-12-22 thesis user] Sec. 4.2.1: desired force f_d decomposed into magnitude and
#   direction r_hat(theta, phi) in the actuator frame (FEM_sim doc/pdf/2026-12-17_zh.pdf, Eq. (4)):
#   theta in [0, 180] deg = polar angle from +z_a ; phi in [0, 360) deg = azimuth from +x_a about z_a.
#   Output: thesis/figures/ch4/ch4-2/fig4-2-1_force_direction.png  (Times New Roman, rule 4)
import os
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import proj3d
from matplotlib.patches import FancyArrowPatch

plt.rcParams.update({'font.family': 'Times New Roman', 'mathtext.fontset': 'custom',
                     'mathtext.rm': 'Times New Roman', 'mathtext.it': 'Times New Roman:italic',
                     'mathtext.bf': 'Times New Roman:bold', 'font.size': 22})

class Arrow3D(FancyArrowPatch):
    def __init__(self, xs, ys, zs, *a, **k):
        k.setdefault('shrinkA', 0); k.setdefault('shrinkB', 0)   # [2026-12-22] no gap at the end points
        super().__init__((0, 0), (0, 0), *a, **k); self._v = (xs, ys, zs)
    def do_3d_projection(self, renderer=None):
        xs, ys, zs = proj3d.proj_transform(*self._v, self.axes.M)
        self.set_positions((xs[0], ys[0]), (xs[1], ys[1])); return np.min(zs)

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'figures', 'ch4', 'ch4-2', 'fig4-2-1_force_direction.png'))
TH, PH, R = np.deg2rad(50), np.deg2rad(40), 1.0           # illustrative direction
f = R * np.array([np.sin(TH) * np.cos(PH), np.sin(TH) * np.sin(PH), np.cos(TH)])
fp = np.array([f[0], f[1], 0.0])                           # projection on x_a y_a plane

fig = plt.figure(figsize=(6.4, 6.0))
ax = fig.add_subplot(111, projection='3d'); ax.set_axis_off()
ax.view_init(elev=22, azim=28); ax.set_box_aspect((1, 1, 1))
L = 1.25
kw = dict(mutation_scale=22, arrowstyle='-|>', color='k', lw=1.6)
for v, lab, off in [((L, 0, 0), r'$x_a$', (0.10, -0.06, -0.06)), ((0, L, 0), r'$y_a$', (0.0, 0.10, -0.04)),
                    ((0, 0, L), r'$z_a$', (0.0, 0.0, 0.08))]:
    ax.add_artist(Arrow3D([0, v[0]], [0, v[1]], [0, v[2]], **kw))
    ax.text(v[0] + off[0], v[1] + off[1], v[2] + off[2], lab, fontsize=26, ha='center', va='center')
ax.add_artist(Arrow3D([0, f[0]], [0, f[1]], [0, f[2]], mutation_scale=24, arrowstyle='-|>', color=(0.85, 0.1, 0.1), lw=2.6))
ax.text(f[0] * 1.12, f[1] * 1.12, f[2] * 1.10, r'$\mathbf{f}_d$', color=(0.85, 0.1, 0.1), fontsize=28)
ax.plot([0, fp[0]], [0, fp[1]], [0, 0], '--', color='0.35', lw=1.4)
ax.plot([fp[0], f[0]], [fp[1], f[1]], [0, f[2]], '--', color='0.35', lw=1.4)
CB, CG = (0.05, 0.1, 0.95), (0.05, 0.55, 0.2)
def arc_arrow(P, c):                                       # [2026-12-22 user] arc with an arrowhead at its end (positive sense)
    ax.plot(P[:-1, 0], P[:-1, 1], P[:-1, 2], color=c, lw=2, solid_capstyle='round')
    ax.add_artist(Arrow3D(P[-8:, 0][[0, -1]], P[-8:, 1][[0, -1]], P[-8:, 2][[0, -1]],
                          mutation_scale=18, arrowstyle='-|>', color=c, lw=2))
t = np.linspace(0, TH, 80); r1 = 0.42                     # theta arc: from +z_a towards f_d
arc_arrow(np.c_[r1 * np.sin(t) * np.cos(PH), r1 * np.sin(t) * np.sin(PH), r1 * np.cos(t)], CB)
ax.text(0.50 * np.sin(TH / 2) * np.cos(PH), 0.50 * np.sin(TH / 2) * np.sin(PH), 0.50 * np.cos(TH / 2) + 0.03,
        r'$\theta$', color=(0.05, 0.1, 0.95), fontsize=26)
p = np.linspace(0, PH, 80); r2 = 0.45                     # phi arc: from +x_a about z_a (counter-clockwise)
arc_arrow(np.c_[r2 * np.cos(p), r2 * np.sin(p), 0 * p], CG)
ax.text(0.66 * np.cos(PH / 2), 0.66 * np.sin(PH / 2), -0.10, r'$\phi$', color=CG, fontsize=26)   # [2026-12-22] label clear of the arc
ax.set_xlim(-0.2, 1.1); ax.set_ylim(-0.2, 1.1); ax.set_zlim(-0.15, 1.15)
fig.savefig(OUT, dpi=300, bbox_inches='tight', pad_inches=0.02)
print('wrote', OUT)
