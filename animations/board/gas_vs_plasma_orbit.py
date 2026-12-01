"""One test particle, same box, same start, same speed, same clock.

gas:    hard spheres of radius d: straight segments, rare large kinks.
plasma: Debye-screened charges: many simultaneous weak deflections,
        smooth wandering path.
Usage: python gas_vs_plasma_orbit.py gas|plasma
"""

import sys

import numpy as np
from matplotlib.animation import FuncAnimation
from matplotlib.patches import Circle

import style as S

MODE = sys.argv[1]
LX, LY = 16.0, 9.0
rng = np.random.default_rng(11)
NF = 18 * S.FPS
DT = 0.002
SUB = 20                # steps per frame; speed 1 -> 0.72 length per second
x0 = np.array([2.0, 4.5])
v0 = np.array([1.0, 0.25])
v0 /= np.linalg.norm(v0)

fig = S.figure()
ax = fig.add_axes([0, 0, 1, 1])
ax.set_xlim(0, LX)
ax.set_ylim(0, LY)
ax.set_aspect("equal")
ax.axis("off")

if MODE == "gas":
    D = 0.32
    NS = 55
    cen = np.c_[rng.uniform(1.5, LX - 0.5, NS), rng.uniform(0.5, LY - 0.5, NS)]
    cen = cen[np.linalg.norm(cen - x0, axis=1) > 1.0]
    cen = cen[(np.abs(cen[:, 1] - x0[1]) > 0.5) | (cen[:, 0] > 5)]
    for c in cen:
        ax.add_patch(Circle(c, D, fc="#2A3340", ec=S.FAINT, lw=1.2))
    ax.text(0.3, 8.6, r"$V(r)=\infty,\ r<d$", fontsize=30, color=S.MUTED, va="top")
else:
    NS = 900
    LD = 1.2
    K = 0.006
    cen = np.c_[rng.uniform(0, LX, NS), rng.uniform(0, LY, NS)]
    q = np.where(np.arange(NS) % 2 == 0, 1.0, -1.0)
    for c, qq in zip(cen, q):
        if qq > 0:
            ax.plot(*c, marker="^", ms=7, color=S.VERMILION, alpha=0.75, lw=0)
        else:
            ax.plot(*c, marker="o", ms=5, color=S.BLUE, alpha=0.55, lw=0)
    ax.text(0.3, 8.6, r"$V(r)\propto \mathrm{e}^{-r/\lambda_\mathrm{D}}/r$",
            fontsize=30, color=S.MUTED, va="top")

pos = x0.copy()
vel = v0.copy()


def accel(p):
    d = p - cen
    d -= np.round(d / [LX, LY]) * [LX, LY]
    r = np.sqrt((d ** 2).sum(1) + 0.03 ** 2)
    # test electron (q=-1): F = -q_j grad V, attracted by ions
    f = (-q * K * np.exp(-r / LD) * (1 / r ** 2 + 1 / (LD * r)))[:, None] * d / r[:, None]
    return f.sum(0)


def step_gas():
    global pos, vel
    pn = pos + vel * DT
    d = pn - cen
    r = np.linalg.norm(d, axis=1)
    j = np.argmin(r)
    if r[j] < D:
        nrm = d[j] / r[j]
        if vel @ nrm < 0:
            vel = vel - 2 * (vel @ nrm) * nrm
        pn = pos + vel * DT
    pos = pn


acc = accel(pos) if MODE == "plasma" else None


def step_plasma():
    global pos, vel, acc
    vh = vel + 0.5 * DT * acc
    pos = pos + DT * vh
    acc = accel(pos)
    vel = vh + 0.5 * DT * acc


for wall in range(2):
    pass

path = [pos.copy()]
line = ax.plot([], [], color=S.ORANGE if MODE == "plasma" else S.INK, lw=2.4)[0]
dot = ax.plot([], [], "o", color=S.GREEN, ms=11)[0]


def wrap():
    """Periodic box: no wall kinks that look like collisions."""
    global pos
    w = np.mod(pos, [LX, LY])
    jumped = np.any(w != pos)
    pos = w
    return jumped


def update(fr):
    for _ in range(SUB):
        (step_gas if MODE == "gas" else step_plasma)()
        if wrap():
            path.append(np.array([np.nan, np.nan]))
    path.append(pos.copy())
    p = np.array(path)
    line.set_data(p[:, 0], p[:, 1])
    dot.set_data([pos[0]], [pos[1]])
    return line, dot


anim = FuncAnimation(fig, update, frames=NF, blit=False)
S.save(anim, fig, f"orbit_{MODE}")
