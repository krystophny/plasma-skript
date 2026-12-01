"""f(x, v, t) of an off-centre blob in the pendulum well a = -sin x.

vlasov: collisionless; f is carried along orbits, filaments, area conserved.
bgk:    same start and clock plus collisions that redraw v from the local
        Maxwellian (rate nu): filaments smear out, f(v) relaxes.
Usage: python phase_space_blob.py vlasov|bgk
"""

import sys

import numpy as np
from matplotlib.animation import FuncAnimation
from matplotlib.colors import PowerNorm

import style as S

MODE = sys.argv[1]
NU = 0.15 if MODE == "bgk" else 0.0
rng = np.random.default_rng(2)
NP = 400_000
x = rng.normal(-1.2, 0.35, NP)
v = rng.normal(0.9, 0.2, NP)
DT = 0.02
SUB = 3
NF = 16 * S.FPS
NXB, NVB = 200, 160
xe = np.linspace(-np.pi, np.pi, NXB + 1)
ve = np.linspace(-2.6, 2.6, NVB + 1)


def wrap(x):
    return (x + np.pi) % (2 * np.pi) - np.pi


def step():
    global x, v
    v += -np.sin(x) * DT / 2
    x = wrap(x + v * DT)
    v += -np.sin(x) * DT / 2
    if NU > 0:
        hit = rng.random(NP) < NU * DT
        ib = np.clip(np.digitize(x, xe) - 1, 0, NXB - 1)
        cnt = np.bincount(ib, minlength=NXB)
        su = np.bincount(ib, v, NXB)
        su2 = np.bincount(ib, v * v, NXB)
        u = su / np.maximum(cnt, 1)
        T = np.maximum(su2 / np.maximum(cnt, 1) - u * u, 1e-4)
        k = ib[hit]
        v[hit] = u[k] + np.sqrt(T[k]) * rng.standard_normal(hit.sum())


fig = S.figure()
ax = fig.add_axes([0.07, 0.13, 0.62, 0.8])
mx = fig.add_axes([0.73, 0.13, 0.22, 0.8], sharey=ax)


def hist():
    h, _, _ = np.histogram2d(x, v, bins=[xe, ve])
    return h.T


H0 = hist()
VMAX = H0.max() * 0.25
im = ax.imshow(H0, origin="lower", extent=[xe[0], xe[-1], ve[0], ve[-1]],
               aspect="auto", cmap=S.DENSITY, norm=PowerNorm(0.45, vmin=0, vmax=VMAX))
X, V = np.meshgrid(np.linspace(-np.pi, np.pi, 300), np.linspace(-2.6, 2.6, 300))
ax.contour(X, V, V ** 2 / 2 - np.cos(X), levels=[1.0], colors=[S.FAINT],
           linewidths=1.2, linestyles="--")
ax.set_xlabel(r"$x$", fontsize=30)
ax.set_ylabel(r"$v$", fontsize=30)
ax.set_xticks([-np.pi, 0, np.pi], [r"$-\pi$", "0", r"$\pi$"])
ax.set_yticks([-2, 0, 2])
ax.text(-3.0, 2.35, r"$f(x,v,t)$", fontsize=32, color=S.INK, va="top")
ax.text(3.0, 2.35, r"$C[f]=0$" if NU == 0 else r"$C[f]\neq 0$",
        fontsize=30, color=S.MUTED, ha="right", va="top")
vc = 0.5 * (ve[1:] + ve[:-1])
fv0 = H0.sum(1) / (NP * (ve[1] - ve[0]))
(mline,) = mx.plot(fv0, vc, color=S.BLUE, lw=2.5)
mx.plot(fv0, vc, color=S.FAINT, lw=1.2, ls="--")
mx.set_xlabel(r"$\int f\,\mathrm{d}x$", fontsize=28)
mx.set_xlim(0, fv0.max() * 1.05)
mx.tick_params(labelleft=False)
mx.set_xticks([])
clock = fig.text(0.95, 0.95, "", fontsize=28, color=S.MUTED, ha="right")


def update(fr):
    if fr > 0:
        for _ in range(SUB):
            step()
    h = hist()
    im.set_data(h)
    mline.set_xdata(h.sum(1) / (NP * (ve[1] - ve[0])))
    clock.set_text(rf"$\omega_0 t = {fr * SUB * DT:.1f}$")
    return im, mline


anim = FuncAnimation(fig, update, frames=NF, blit=False)
S.save(anim, fig, f"phase_space_blob_{MODE}")
