"""Mean free path: a point particle sweeps a band of width 2a (2D cross
section sigma = 2a) through targets of density n. A collision happens when a
target centre enters the band; the free lengths l_i fill a histogram that
approaches exp(-l/lambda)/lambda with lambda = 1/(n sigma)."""

import numpy as np
from matplotlib.animation import FuncAnimation
from matplotlib.patches import Circle, Polygon

import style as S

rng = np.random.default_rng(5)
LX, LY = 13.0, 9.0
A = 0.2
SIG = 2 * A
NT = 260
n = NT / (LX * LY)
LAM = 1 / (n * SIG)
cen = np.c_[rng.uniform(0, LX, NT), rng.uniform(0, LY, NT)]

# histogram statistics from a long independent run (periodic box)
def free_lengths(m, seed):
    """Ray casting in an independent periodic target field (3x3 images)."""
    r = np.random.default_rng(seed)
    tg = np.c_[r.uniform(0, LX, NT), r.uniform(0, LY, NT)]
    img = np.concatenate([tg + [i * LX, j * LY] for i in (-1, 0, 1) for j in (-1, 0, 1)])
    out = []
    for _ in range(m):
        p = r.uniform([0, 0], [LX, LY])
        ang = r.uniform(0, 2 * np.pi)
        u = np.array([np.cos(ang), np.sin(ang)])
        d = img - p
        s = d @ u
        ok = (s > 0) & ((d ** 2).sum(1) - s ** 2 < A ** 2)
        if ok.any():
            out.append(s[ok].min())
    return np.array(out)

# animated single particle: exact ray casting against the targets
def next_hit(p, u, skip):
    d = cen - p
    s = d @ u
    perp2 = (d ** 2).sum(1) - s ** 2
    ok = (s > 1e-9) & (perp2 < A ** 2)
    ok[skip] = False
    if not ok.any():
        return None, None
    j = np.argmin(np.where(ok, s, np.inf))
    return j, s[j]

segs = []
p = np.array([1.0, 4.5])
u = np.array([1.0, 0.0])
skip = -1
while len(segs) < 40:
    j, s = next_hit(p, u, skip)
    # wall: periodic wrap shown as a restart on the opposite side
    tw = min(((LX - p[0]) / u[0]) if u[0] > 0 else (-p[0] / u[0]) if u[0] < 0 else np.inf,
             ((LY - p[1]) / u[1]) if u[1] > 0 else (-p[1] / u[1]) if u[1] < 0 else np.inf)
    if j is None or s > tw:
        q = p + tw * u
        segs.append((p.copy(), q.copy(), False))
        p = np.mod(q + 1e-6 * u, [LX, LY])
        skip = -1
        continue
    q = p + s * u
    segs.append((p.copy(), q.copy(), True))
    ang = rng.uniform(0, 2 * np.pi)
    u = np.array([np.cos(ang), np.sin(ang)])
    p = q
    skip = j

L_all = free_lengths(4000, 9)

fig = S.figure()
ax = fig.add_axes([0.0, 0.0, 0.62, 1.0])
ax.set_xlim(0, LX)
ax.set_ylim(0, LY)
ax.set_aspect("equal")
ax.axis("off")
for c in cen:
    ax.add_patch(Circle(c, 0.06, color=S.MUTED, lw=0))
ax.plot([0, LX, LX, 0, 0], [0, 0, LY, LY, 0], color=S.GRID, lw=1)

hx = fig.add_axes([0.68, 0.17, 0.29, 0.6])
bins = np.linspace(0, 4, 21)
ll = np.linspace(0, 4, 200)
hx.plot(ll, np.exp(-ll), color=S.VERMILION, lw=2.5)
hx.set_xlim(0, 4)
hx.set_ylim(0, 1.15)
hx.set_xlabel(r"$\ell/\lambda_\mathrm{mfp}$", fontsize=28)
hx.set_ylabel(r"$p(\ell)\,\lambda_\mathrm{mfp}$", fontsize=28)
hx.text(1.2, 0.7, r"$\mathrm{e}^{-\ell/\lambda_\mathrm{mfp}}$", color=S.VERMILION, fontsize=32)
bars = hx.bar(bins[:-1], np.zeros(20), width=0.2, align="edge",
              color=S.BLUE, alpha=0.75, lw=0)
mean_t = fig.text(0.68, 0.88, "", fontsize=30)
fig.text(0.68, 0.94, r"$\lambda_\mathrm{mfp} = 1/(n\sigma),\ \ \sigma = 2a$", fontsize=30,
         color=S.MUTED)

# timeline: speed 1.6 length units per second, segment by segment
SPEED = 2.2 / S.FPS
times = []
t = 0
for a, b, hit in segs:
    times.append((t, t + np.linalg.norm(b - a)))
    t += np.linalg.norm(b - a)
NF = min(int(t / SPEED) + 2 * S.FPS, 26 * S.FPS)
band_art = []
path_art = []
hit_art = []


def band(a, b):
    d = b - a
    nrm = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-12)
    return [a + A * nrm, b + A * nrm, b - A * nrm, a - A * nrm]


cur_band = Polygon(band(segs[0][0], segs[0][0]), closed=True,
                   fc=S.ORANGE, alpha=0.28, lw=0)
ax.add_patch(cur_band)
cur_line = ax.plot([], [], color=S.ORANGE, lw=2.2)[0]
dot = ax.plot([], [], "o", color=S.GREEN, ms=10, zorder=10)[0]
done = []


def update(fr):
    tt = fr * SPEED
    for k, ((a, b, hit), (t0, t1)) in enumerate(zip(segs, times)):
        if tt >= t1 and k not in done:
            done.append(k)
            ax.plot([a[0], b[0]], [a[1], b[1]], color=S.FAINT, lw=1.4)
            if hit:
                ax.add_patch(Circle(b, A, fill=False, ec=S.VERMILION, lw=2))
        if t0 <= tt < t1:
            q = a + (b - a) * (tt - t0) / (t1 - t0)
            cur_band.set_xy(band(a, q))
            cur_line.set_data([a[0], q[0]], [a[1], q[1]])
            dot.set_data([q[0]], [q[1]])
    # histogram fills over the run
    m = int(len(L_all) * min(1, fr / (0.8 * NF)))
    if m > 0:
        h, _ = np.histogram(L_all[:m] / LAM, bins=bins, density=True)
        for r, hh in zip(bars, h):
            r.set_height(hh)
        mean_t.set_text(rf"$\langle \ell \rangle = {L_all[:m].mean() / LAM:.2f}\,\lambda_\mathrm{{mfp}}$")
    return ()


anim = FuncAnimation(fig, update, frames=NF, blit=False)
S.save(anim, fig, "mean_free_path")
