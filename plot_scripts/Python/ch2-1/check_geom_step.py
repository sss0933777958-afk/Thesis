# -*- coding: utf-8 -*-
"""check_geom_step.py -- geometry check of cad/Step_pole_block.STEP (step length STEP_L, user 2026-11-29).
(a) x-z section at y = 0, (b) x-y section through the half-thickness front (z = -2.25 mm),
(c) x-y section through the removed upper half (z = -0.75 mm). Thesis display frame: pole body along -x.
Output: thesis/figures/ch2/ch2-1/check_geom_Step_pole_block.png
"""
import os, numpy as np, cadquery as cq, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
STEP = r"D:\Maxwell_sim\Single_pole\cad\Step_pole_block.STEP"
STEP_L = 3.0                                      # step length [mm], for the plot window
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "..", "figures", "ch2", "ch2-1", "check_geom_Step_pole_block.png")
solid = cq.importers.importStep(STEP).solids().vals()[0]

def section(origin, normal):
    pl = cq.Plane(origin=origin, xDir=(1, 0, 0), normal=normal)
    face = cq.Workplane(pl).rect(200, 200).extrude(1e-4, both=True).val()  # thin slab
    return solid.intersect(face)

def edges_xy(sec, ia, ib):
    segs = []
    for e in sec.Edges():
        pts = np.array([[p.x, p.y, p.z] for p in e.positions(np.linspace(0, 1, 30))])
        segs.append(pts[:, [ia, ib]])
    return segs

panels = [("(a) x-z, y = 0", section((0, 0, 0), (0, 1, 0)), 0, 2, (-STEP_L - 1, 1), (-3.5, 0.5)),
          ("(b) x-y, z = -2.25", section((0, 0, -2.25), (0, 0, 1)), 0, 1, (-STEP_L - 1, 1), (-1.2, 1.2)),
          ("(c) x-y, z = -0.75", section((0, 0, -0.75), (0, 0, 1)), 0, 1, (-STEP_L - 1, 1), (-1.2, 1.2))]
fig, axs = plt.subplots(1, 3, figsize=(30, 10))
for ax, (ttl, sec, ia, ib, xl, yl) in zip(axs, panels):
    for s in edges_xy(sec, ia, ib):
        ax.plot(-s[:, 0], s[:, 1], "k-", lw=3)          # mirror x: pole body on -x
    ax.axvline(0, color=(0.85, 0.1, 0.1), lw=2, ls="--")
    ax.set_xlim(xl); ax.set_ylim(yl); ax.set_aspect("equal")
    ax.set_title(ttl, fontsize=36, fontweight="bold")
    ax.set_xlabel("x (mm)", fontsize=36); ax.set_ylabel(("z" if ib == 2 else "y") + " (mm)", fontsize=36)
    ax.tick_params(labelsize=30, width=3)
    for sp in ax.spines.values(): sp.set_linewidth(4)
fig.tight_layout(); fig.savefig(OUT, dpi=80); print("wrote", os.path.abspath(OUT))
