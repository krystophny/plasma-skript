"""Particles stream through a fixed phase-space cell dx dv.

Harmonic force a = -omega^2 x, so phase-space orbits are circles. The cell
sits at x < 0, v > 0: particles enter through the left side (side 3, x-flux
v f) and the bottom (side 1, v-flux a f) and leave through the right (side 4)
and the top (side 2). Rare collisions jump v at fixed x. Counters prove
N(t) - N(0) = (1 - 2) + (3 - 4) + C exactly.
"""

import numpy as np
from matplotlib.animation import FuncAnimation
from matplotlib.patches import Rectangle

import style as S

rng = np.random.default_rng(3)
NP = 7000
x = rng.normal(-0.4, 0.75, NP)
v = rng.normal(0.4, 0.75, NP)
X0, X1, V0, V1 = -1.3, -0.5, 0.5, 1.3       # cell, sides 3 4 1 2
NU = 0.12                                    # collision rate [1/time]
DT = 0.004
SUB = 4                                      # substeps per frame
NF = 21 * S.FPS
FLASH = 14                                   # frames a crossing stays coloured


def inside(x, v):
    return (x > X0) & (x < X1) & (v > V0) & (v < V1)


fig = S.figure()
ax = fig.add_axes([0.06, 0.1, 0.56, 0.84])
ax.set_xlim(-2.6, 1.2)
ax.set_ylim(-1.4, 2.4)
ax.set_aspect("equal")
ax.spines["left"].set_position("zero")
ax.spines["bottom"].set_position("zero")
ax.set_xticks([])
ax.set_yticks([])
ax.text(1.18, -0.12, r"$x$", ha="right", va="top", fontsize=34)
ax.text(0.05, 2.36, r"$v$", ha="left", va="top", fontsize=34)
for r in (0.5, 1.0, 1.5, 2.0, 2.5):
    t = np.linspace(0, 2 * np.pi, 300)
    ax.plot(r * np.cos(t), r * np.sin(t), color=S.GRID, lw=0.8, zorder=0)
ax.add_patch(Rectangle((X0, V0), X1 - X0, V1 - V0, fill=False,
                       ec=S.INK, lw=2.5, zorder=5))
lab = dict(fontsize=30, color=S.INK, ha="center", va="center", zorder=6)
ax.text((X0 + X1) / 2, V0 - 0.1, "1", **lab)
ax.text((X0 + X1) / 2, V1 + 0.1, "2", **lab)
ax.text(X0 - 0.1, (V0 + V1) / 2, "3", **lab)
ax.text(X1 + 0.1, (V0 + V1) / 2, "4", **lab)
ax.text(X0, V0 - 0.27, r"$x$", fontsize=26, ha="center", color=S.MUTED)
ax.text(X1, V0 - 0.27, r"$x+\mathrm{d}x$", fontsize=26, ha="center", color=S.MUTED)
ax.text(X0 - 0.27, V0, r"$v$", fontsize=26, va="center", ha="right", color=S.MUTED)
ax.text(X0 - 0.27, V1, r"$v+\mathrm{d}v$", fontsize=26, va="center", ha="right", color=S.MUTED)
ax.text(-2.55, 2.3, r"$\dot x = v,\quad \dot v = a = -\omega^2 x$",
        fontsize=28, color=S.MUTED, va="top")

sc = ax.scatter(x, v, s=5, c=S.BLUE, lw=0, zorder=3)
jumps = ax.plot([], [], color=S.PURPLE, lw=2, ls=(0, (2, 2)), zorder=4)[0]

# bookkeeping panel
tx = fig.add_axes([0.66, 0.1, 0.32, 0.84])
tx.axis("off")
rows = [("1", S.GREEN, r"$+$"), ("2", S.VERMILION, r"$-$"),
        ("3", S.GREEN, r"$+$"), ("4", S.VERMILION, r"$-$"),
        ("C", S.PURPLE, r"$\pm$")]
cnt_text = []
for i, (k, c, sgn) in enumerate(rows):
    y = 0.92 - 0.1 * i
    tx.text(0.05, y, k, color=c, fontsize=32, va="center")
    tx.text(0.2, y, sgn, color=c, fontsize=32, va="center")
    cnt_text.append(tx.text(0.62, y, "0", color=S.INK, fontsize=32,
                            va="center", ha="right"))
tx.plot([0.0, 0.7], [0.43, 0.43], color=S.MUTED, lw=1.2)
tx.set_xlim(0, 1)
tx.set_ylim(0, 1)
sum_text = tx.text(0.62, 0.36, "0", fontsize=32, ha="right", va="center")
tx.text(0.05, 0.36, r"$\Sigma$", fontsize=32, va="center")
dn_text = tx.text(0.62, 0.24, "0", fontsize=32, ha="right", va="center")
tx.text(0.05, 0.24, r"$\Delta N$", fontsize=32, va="center")
tx.text(0.05, 0.1, r"$N = f\,\mathrm{d}x\,\mathrm{d}v$", fontsize=30,
        va="center", color=S.MUTED)
clock = tx.text(0.05, 0.0, "", fontsize=28, color=S.MUTED, va="center")

counts = np.zeros(5, int)
N0 = inside(x, v).sum()
last = np.full(NP, -10**6)
kind = np.zeros(NP, int)          # 1 entered, 2 left, 3 collision
state = {"t": 0.0, "segs": []}


def step():
    global x, v
    ins = inside(x, v)
    # exact harmonic rotation over DT
    c, s = np.cos(DT), np.sin(DT)
    xn = c * x + s * v
    vn = -s * x + c * v
    insn = inside(xn, vn)
    # side of crossing: compare coordinates before/after
    enter = ~ins & insn
    leave = ins & ~insn
    for idx in np.nonzero(enter)[0]:
        if x[idx] <= X0:
            counts[2] += 1
        else:
            counts[0] += 1
    for idx in np.nonzero(leave)[0]:
        if xn[idx] >= X1:
            counts[3] += 1
        else:
            counts[1] += 1
    x, v = xn, vn
    hits = np.nonzero(rng.random(NP) < NU * DT)[0]
    for idx in hits:
        before = inside(x[idx], v[idx])
        vnew = v[idx] + rng.normal(0, 0.3)
        after = inside(x[idx], vnew)
        if before != after:
            counts[4] += 1 if after else -1
            state["segs"].append((x[idx], v[idx], vnew, 0))
        v[idx] = vnew
    return enter, leave, hits


def update(fr):
    for _ in range(SUB):
        e, l, h = step()
        last[e] = fr
        kind[e] = 1
        last[l] = fr
        kind[l] = 2
        last[h] = fr
        kind[h] = 3
    state["t"] += SUB * DT
    age = fr - last
    col = np.tile(np.array(mpl_rgb(S.BLUE)), (NP, 1))
    on = age < FLASH
    col[on & (kind == 1)] = mpl_rgb(S.GREEN)
    col[on & (kind == 2)] = mpl_rgb(S.VERMILION)
    col[on & (kind == 3)] = mpl_rgb(S.PURPLE)
    sizes = np.where(on, 22, 5)
    sc.set_offsets(np.c_[x, v])
    sc.set_color(col)
    sc.set_sizes(sizes)
    segs = [(a, b, c, k + 1) for a, b, c, k in state["segs"] if k < 3 * FLASH]
    state["segs"] = segs
    xs, ys = [], []
    for a, b, c, _ in segs:
        xs += [a, a, np.nan]
        ys += [b, c, np.nan]
    jumps.set_data(xs, ys)
    for i in range(5):
        sign = 1 if i in (0, 2) else (-1 if i in (1, 3) else 1)
        val = sign * counts[i] if i < 4 else counts[4]
        cnt_text[i].set_text(f"{val:+d}" if i == 4 else f"{counts[i]:d}")
    total = counts[0] - counts[1] + counts[2] - counts[3] + counts[4]
    sum_text.set_text(f"{total:+d}")
    dn_text.set_text(f"{inside(x, v).sum() - N0:+d}")
    clock.set_text(rf"$\omega t = {state['t']:.2f}$")
    return sc, jumps


def mpl_rgb(h):
    import matplotlib.colors as mc
    return mc.to_rgba(h)


anim = FuncAnimation(fig, update, frames=NF, blit=False)
S.save(anim, fig, "phase_space_box")
