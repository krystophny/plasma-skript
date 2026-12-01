"""Fixed random point sets for the CeTZ sketches (seeded, reproducible)."""
import json
import numpy as np

r = np.random.default_rng(7)
# phase-space sample: n(x) ~ 1 + 0.6 sin(2 pi x), Maxwellian v
xs = []
while len(xs) < 700:
    x = r.uniform()
    if r.uniform() * 1.6 < 1 + 0.6 * np.sin(2 * np.pi * x):
        xs.append(x)
xs = np.array(xs)
vs = np.clip(r.normal(0, 1, xs.size), -2.9, 2.9)
# mean-free-path targets in a 13 x 5 field, kept off the cylinder axis except one
tg = np.c_[r.uniform(0.3, 13, 70), r.uniform(0.3, 5.7, 70)]
tg = tg[np.abs(tg[:, 1] - 3.0) > 0.45]
# plasma neighbours inside a Debye sphere (disk, radius 1) and gas neighbours
pl = []
while len(pl) < 90:
    p = r.uniform(-1, 1, 2)
    if p @ p < 1 and p @ p > 0.01:
        pl.append(p)
gas = np.c_[r.uniform(-2.2, 2.2, 7), r.uniform(-2.2, 2.2, 7)]
json.dump({"x": xs.round(4).tolist(), "v": vs.round(4).tolist(),
           "targets": tg.round(3).tolist(), "plasma": np.array(pl).round(3).tolist(),
           "gas": gas.round(3).tolist()}, open(__file__.replace(".py", ".json"), "w"))
