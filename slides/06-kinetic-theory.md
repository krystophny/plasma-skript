# Kinetic theory

Deck `06-kinetic-theory.typ` (2026-11-24): from flows to the distribution
function and the Vlasov equation for given fields. Order chosen by Chris:
Lagrange/Euler, advection operator, volume change (Arnold §16), distribution
function, phase-space flow, one species in a given field, delta peaks and
smoothing, many-particle distribution and marginal, then interactions and
collisions (6.1) leading to the Boltzmann equation. Figures: `derivations/plot_phase_space_flow.py` (all trajectories
RK4, areas and densities computed from them).

Board route (2026-12-01), before page 1 below: exam question 3 (a)-(f) as
pictures, formulas and names only, without page titles; Chris derives on the
board. Drawings in `kinetic-board.typ` (CeTZ, fixed point sets from
`kinetic-board-points.py`); the phase-space cell follows the idea of Inan and
Gołkowski (2011) Fig. 3.3 in an own drawing. New animations: matplotlib sources
in `animations/board/`, registered as supplementary chapter-6 animations.

| Q | Section | Pages | Content |
|---|---|---|---|
| a | 6.1 | `orbit-gas`, `orbit-plasma`; board, 4 steps; `small-angle-deflections` | V(r) hard sphere vs screened Coulomb, d ≪ n^(−1/3) vs N_D ≫ 1, Δθ ~ 1 vs ΣΔθ² ~ 1, ν = nσv, ν_ei |
| b | 6.1 | board, 5 steps; `mean-free-path`; board, 3 steps | swept cylinder σ = πa², nσλ = 1, λ = 1/(nσ), ν = v/λ, S = e^(−ℓ/λ); b90, ln Λ, σ_C ∝ ln Λ/v⁴, λ ∝ T²/(n ln Λ), Kn, air 70 nm vs tokamak 10 km |
| c | 6.2 | board, 4 steps; `particles-to-moments` | particles in (x, v), cell ΔN, dN = f d³r d³v, n = ∫ f d³v, N, Maxwellian |
| d | 6.4 | `phase-space-box`; board, 8 steps; board, 4 steps; `phase-space-blob-vlasov`, `phase-space-blob-bgk`, `hard-sphere-relaxation` | fluxes through sides 1–4 and collision jumps C, balance, Taylor, 1D and 6D conservative form; f under free streaming, force, collisions |
| e | 6.3 | `euler-lagrange`; board, 4 steps | parcel (Lagrange), probe (Euler), chain rule, D/Dt in phase space |
| f | 6.4 | board, 4 steps; `phase-space-advection` | conservative form, product rule with ∇_r·v = 0 and ∇_v·(v×B) = 0, convective form, Vlasov, Liouville |
| all | — | summary | one cell per question |

| # | Section | Page | Content |
|---|---|---|---|
| 1 | — | Title | |
| 2 | 6.3 | Lagrangian and Eulerian descriptions | `flow_lagrange_euler`: cellular flow u = (sin πx cos πy, −cos πx sin πy); parcel paths with equal-time dots vs the field on a grid with a fixed probe; steady ∂u/∂t = 0. |
| 3 | 6.3 | Advection operator (2 steps) | `advection_probe`: bump g0(x − ut) at t = 0, 1, probe x_p; g at the probe vs along a parcel. Chain rule → D/Dt = ∂t + u·∇; Dg/Dt = 0 ⇒ ∂t g = −u·∇g. |
| 4 | 6.3 | Volume carried by a flow | `volume_flow`: square patch in the cellular flow (area 1.00 at t = 0.6, 1.2) and in u = (0.6 sin πx, 0) (1.63 at t = 0.9, 0.22 at t = 2.2). |
| 5 | 6.3 | Volume change of a flow (6 steps) | Arnold §16: flow map, V(t) = ∫ det ∂x/∂x0, I + tA, det = 1 + t tr A, tr A = ∇·u, dV/dt = ∫ ∇·u; ∇·u = 0 ⇔ volumes conserved (incompressible). |
| 6 | 6.2 | Distribution function | `distribution_cells`: 3000 particles, n(x) ∝ 1 + 0.6 sin 2πx, Maxwellian v; one counting cell ΔN; marginal histograms with exact curves. dN = f d³r d³v, n = ∫ f d³v. |
| 7 | 6.3 | Flow in phase space | `phase_space_flow`: free streaming shears a disk in (x, v), area 1.00; E ⊥ B rotates a velocity-space disk about v_E (ion, clockwise). ∇_z·ż = ∇_r·v + ∇_v·a = 0. |
| 8 | 6.4 | Non-interacting particles in a given field | `vlasov_well`: pendulum well, f(z, t) = f0(z0(z, t)) by backward characteristics at ω0t = 0, 8, 40 (filamentation); n(x, t) below. |
| 9 | 6.4 | Vlasov equation for given fields (4 steps) | number balance → product rule with ∇_z·ż = 0 → Df/Dt = 0 → Vlasov with given E, B. |
| 10 | 6.2 | Many particles as delta peaks (3 steps) | Klimontovich N(z, t) = Σ δ(z − z_i(t)); ∂t N + ż·∇_z N = 0; f_h = K_h * N. Then animations `kernel-smoothing`, `kernel-width` (below). |
| 11 | 6.4 | Smoothing and advection | `smoothing_advection`: 600 particles from f0 advected to ω0t = 8, kernel estimate f_h (h = 0.18) vs exact f; filaments thinner than h blur. |
| 12 | 6.4 | Many-particle distribution and its marginal (4 steps) | `pair_marginal`: N = 2 on a periodic line, F2 = 1 and F2 = 1 + c(x1 − x2) with a correlation hole, both f1 = 1. F_N, Liouville, f1 = N ∫ F_N, uncorrelated F_N = Π f1/N. |

## New visuals (2026-10-26)

Two Manim scenes from `animations/kernel_smoothing.py` (dark animation style,
MP4 and poster registered in `media/animations.json`, posters in
`media/posters/`), for the script section `kinetic-distribution`: how a smooth
density follows from a sum of delta functions. One dimension, periodic domain
of length $L=80\,\Delta$, where $\Delta$ is the mean particle spacing; lengths in
$\Delta$ [1], densities as $n\Delta$ [1] (mean 1). Particles are one ideal-gas
(Poisson) sample of a known density
$n(x)\Delta=c\,[1+0.4\sin(2\pi x/L)+1.5\,e^{-(x-52)^2/(2\cdot4^2)}]$ with
mean one, 83 particles. Kernel
$K_h(u)=e^{-u^2/2h^2}/(\sqrt{2\pi}\,h)$, periodic images included. Checked in
`scripts/check-physics.py` (`KernelSmoothingPhysics`) against an FFT
convolution of a fine particle histogram and a separate Monte Carlo.

**`kernel-smoothing`** (35 s, plays once).
- Shown, x axis $x/\Delta$ [1], y axis $n_h\Delta$ [1]:
  1. particles as dots with arrows, the Klimontovich density
     $N(x)=\sum_i\delta(x-x_i)$ (arrows stand for delta functions of weight 1);
  2. a Gaussian of width $h=1.5\,\Delta$ placed on each particle, left to right,
     and their running sum $n_h(x)=\sum_iK_h(x-x_i)$ (orange);
  3. the same result as a convolution
     $n_h=(K_h*N)(x)=\int K_h(x-x')N(x')\,dx'$: the kernel $K_h(x-x')$ (green,
     to the scale of the density axis) slides along $x$; each particle inside
     it carries a green bar $K_h(x-x_i)$; the same bars stacked at $x$ reach the
     orange curve, which is traced point by point. $K_h$ is even, so the
     flipped kernel looks the same; the slide should say so.
- Message: smoothing is a convolution of the Klimontovich density with a
  kernel; it conserves the particle number ($\int n_h\,dx=N$).

**`kernel-width`** (26 s).
- Computed: the same particles smoothed with $h$ from $0.25\Delta$ to
  $20\Delta$; true $n(x)$ dashed. Lower panel, both axes logarithmic: rms over
  $x$ of the error of $n_h\Delta$ [1] against $h/\Delta$ [1]. Noise
  $n_h-K_h*n$ from 300 independent samples (dots) against the Poisson result
  $\sqrt{\bar n/(2\sqrt\pi\,h)}$ (dashed), bias $K_h*n-n$ (exact, green line),
  total $n_h-n$ (squares); a dashed marker follows the current $h$.
- Shown: $h\ll\Delta$ gives back the spikes (values above 4 are clipped and
  marked with triangles); $h=1.5\Delta$ resolves the bump, rms noise
  $0.43\,\bar n$; $h=20\Delta$ is smooth but the bump is washed out (peak 1.06
  instead of 1.83); the least rms error lies at $h\approx6\Delta$
  (0.27 $\bar n$), where noise and bias are equal and the bump is already
  flattened to 1.31. The best width depends on what is to be resolved.
- Honest statistics: the smoothed density is an estimate. For uncorrelated
  particles its relative noise is $1/\sqrt{N_h}$ with $N_h=2\sqrt\pi\,nh$
  particles per kernel width in 1D and $N_h=n(2\sqrt\pi\,h)^3$ in 3D. The
  measured noise agrees with this to 1 % for $h\le 20\Delta$.
- Link to `thermal-charge-fluctuations` (chapter 4): there the electrons are
  smoothed with a 3D Gaussian of width $0.4\lambda_D$ at $n\lambda_D^3=30$, so
  $N_h=86$ and an uncorrelated gas would show $\delta n_e/n_0=0.11$ rms; the
  Debye-Hückel correlations of the plasma lower this to 0.099
  (`debye_hueckel_variance` in that scene).
- Optional extension, not rendered: the same operation on particle velocities
  gives a smooth $f_h(v)$; the kernel width then trades velocity resolution
  against noise in the same way.
| 13 | 6.4 | Interactions: mean field and collisions (4 steps) | Pair forces; marginal of Liouville gives the f1 equation with −∫ a12·∂f2/∂v1 dz2; f2 = f1 f1 + g12: the product gives the mean field ⟨a⟩ (self-consistent E, B), the correlation g12 gives C[f]. |
| 14 | 6.1 | Mean free path | `free_paths`: 2D rays among random disks (σ = 2a), one path with its collisions, free-path histogram against e^(−ℓ/λ), measured mean 0.93 λ (excluded area of the disks). dS/dℓ = −nσS, λ = 1/(nσ), ν = v/λ. |
| 15 | 6.1 | Coulomb collisions | `coulomb_orbits`: computed repulsive orbits b = 0.25 … 4 b90; measured χ(b) on 2 arctan(b90/b), tail 2 b90/b; ⟨χ²⟩ ∝ ∫ db/b → ln Λ = ln(λ_D/b_min). Rutherford (1911). |
| 16 | 6.1 | Collision frequency and collisionality | `collisionality`: electron λ_mfp = v_th/ν_ei over (n_e, T_e), NRL formulary ν_ei and ln Λ, example plasmas of `si.py` (tokamak core 10⁴ m). ν_ei ∝ n e⁴ ln Λ/(ε0² m² v³), K_n = λ_mfp/L, ντ. |
| 17 | 6.4 | Boltzmann equation (3 steps) | Boltzmann with E, B external plus mean field and C_s; ντ ≪ 1: Vlasov; λ_mfp ≪ L: local Maxwellian, fluid. |
