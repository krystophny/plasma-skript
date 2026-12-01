"""Lagrange vs Euler in one flow: a passive field g(x, t) carried by the
cellular flow u = (sin pi x cos pi y, -cos pi x sin pi y). A parcel (circle)
moves with u and sees constant g (Dg/Dt = 0); a fixed probe (square) sees
dg/dt = -u . grad g."""

import numpy as np
from matplotlib.animation import FuncAnimation

import style as S

NF = 16 * S.FPS
TMAX = 4.0
NX, NY = 200, 100


def u(x, y):
    return (np.sin(np.pi * x) * np.cos(np.pi * y),
            -np.cos(np.pi * x) * np.sin(np.pi * y))


def flow(x, y, t, n=None):
    """RK4 map over time t (t may be negative)."""
    n = n or max(1, int(abs(t) / 0.02))
    h = t / n
    for _ in range(n):
        k1 = u(x, y)
        k2 = u(x + h / 2 * k1[0], y + h / 2 * k1[1])
        k3 = u(x + h / 2 * k2[0], y + h / 2 * k2[1])
        k4 = u(x + h * k3[0], y + h * k3[1])
        x = x + h / 6 * (k1[0] + 2 * k2[0] + 2 * k3[0] + k4[0])
        y = y + h / 6 * (k1[1] + 2 * k2[1] + 2 * k3[1] + k4[1])
    return x, y


def g0(x, y):
    return np.exp(-((x - 0.55) ** 2 + (y - 0.3) ** 2) / 0.02) + \
        0.8 * np.exp(-((x - 1.5) ** 2 + (y - 0.7) ** 2) / 0.03)


gx, gy = np.meshgrid(np.linspace(0, 2, NX), np.linspace(0, 1, NY))
P0 = np.array([0.55, 0.3])        # parcel starts on the first blob
PROBE = np.array([0.8, 0.25])

ts = np.linspace(0, TMAX, NF)
parcel = [P0]
probe_g, parcel_g = [], []
fields = []
for t in ts:
    bx, by = flow(gx, gy, -t)
    fields.append(g0(bx, by))
for i in range(1, NF):
    parcel.append(np.array(flow(*parcel[-1], ts[i] - ts[i - 1], 4)))
parcel = np.array(parcel)
for i, t in enumerate(ts):
    bx, by = flow(*parcel[i], -t)
    parcel_g.append(g0(bx, by))
    bx, by = flow(*PROBE, -t)
    probe_g.append(g0(bx, by))

fig = S.figure()
ax = fig.add_axes([0.05, 0.4, 0.9, 0.55])
im = ax.imshow(fields[0], origin="lower", extent=[0, 2, 0, 1], cmap=S.DENSITY,
               vmin=0, vmax=1, aspect="equal")
ax.streamplot(gx[0], gy[:, 0], *u(gx, gy), color=S.GRID, density=1.0,
              linewidth=0.9, arrowsize=1.2)
ax.set_xticks([])
ax.set_yticks([])
for sp in ax.spines.values():
    sp.set_visible(False)
(trail,) = ax.plot([], [], color=S.INK, lw=1.8, ls=":")
(pd,) = ax.plot([], [], "o", ms=16, mfc="none", mec=S.GREEN, mew=3)
ax.plot(*PROBE, "s", ms=16, mfc="none", mec=S.ORANGE, mew=3)
ax.text(0.02, 0.95, r"$g(\mathbf{x},t)$", fontsize=30, va="top", color=S.INK)

tx = fig.add_axes([0.1, 0.11, 0.72, 0.23])
tx.set_xlim(0, TMAX)
tx.set_ylim(-0.05, 1.1)
tx.set_xlabel(r"$t$", fontsize=28)
tx.set_yticks([0, 1])
(lp,) = tx.plot([], [], color=S.GREEN, lw=3)
(lq,) = tx.plot([], [], color=S.ORANGE, lw=3)
tx.text(TMAX * 1.005, parcel_g[0], r"$g(\mathbf{x}(t),t)$",
        color=S.GREEN, fontsize=26, va="center")
tx.text(-0.08, 0.5, r"$g$", fontsize=28, ha="right", va="center")
legend_q = tx.text(TMAX * 1.005, 0.12, r"$g(\mathbf{x}_\mathrm{p},t)$",
                   color=S.ORANGE, fontsize=26, va="center")


def update(i):
    im.set_data(fields[i])
    trail.set_data(parcel[: i + 1, 0], parcel[: i + 1, 1])
    pd.set_data([parcel[i, 0]], [parcel[i, 1]])
    lp.set_data(ts[: i + 1], parcel_g[: i + 1])
    lq.set_data(ts[: i + 1], probe_g[: i + 1])
    return im, trail, pd, lp, lq


anim = FuncAnimation(fig, update, frames=NF, blit=False)
S.save(anim, fig, "euler_lagrange")
