#import "theme.typ": *
#import "@preview/physica:0.9.8": dv, pdv, grad, div
#import "kinetic-board.typ": board-canvas, board-orbits-range, board-mean-free-path, board-coulomb-mfp, board-distribution, board-box, board-f-sketches, board-convective, board-forms, board-summary
#show: deck.with(chapter: 6)
// Row i appears at build step i + 1, or at steps.at(i); outside a build all show.
#let step-of(i, steps) = if steps == auto { i + 1 } else { steps.at(i) }
#let row(k, label, f) = (reveal(k, text(fill: muted, label)), reveal(k, f))
#let formula-rows(..items, gap: 8mm, steps: auto) = grid(columns: (auto, 1fr), column-gutter: 8mm, row-gutter: gap,
  align: (right + horizon, left + horizon), ..items.pos().enumerate().map(((i, r)) => row(step-of(i, steps), ..r)).flatten())
#let note(body) = text(fill: muted, body)
#let symbols(body) = at(1, 12, y: 146mm, note(body))
#let D = math.upright("D")
#let arnold = [V. I. Arnold, _Mathematical Methods of Classical Mechanics_, 2nd ed., Springer (1989), §16, #link("https://doi.org/10.1007/978-1-4757-2063-1")[doi:10.1007/978-1-4757-2063-1]]

// Board route through exam question 3 (a)-(f): pictures, formulas and names
// only, no page titles; the derivation is spoken and written on the board.
// `title` names the page for the presenter overview only.
#let board(spec, section, title) = build(spec.at(0), page(margin: 10mm, foreground: page-number)[
  #repeat-marker
  #present-page(title: title, section: section)
  #context board-canvas(spec, if build-state.get() == none { spec.at(0) } else { build-state.get() })
])

// ------------------------------------------------ board (a) gas and plasma
#animation-page("orbit-gas", "orbit_gas", section: "kinetic-collisions")
#animation-page("orbit-plasma", "orbit_plasma", section: "kinetic-collisions")
#board(board-orbits-range, "kinetic-collisions", [Hard-sphere and Coulomb collisions])
#animation-page("small-angle-deflections", "small_angle_deflections", section: "kinetic-collisions")

// ------------------------------------------------ board (b) mean free path
#board(board-mean-free-path, "kinetic-collisions", [Mean free path])
#animation-page("mean-free-path", "mean_free_path", section: "kinetic-collisions")
#board(board-coulomb-mfp, "kinetic-collisions", [Coulomb cross section and mean free path])

// ------------------------------------------------ board (c) distribution function
#board(board-distribution, "kinetic-distribution", [Distribution function])
#animation-page("particles-to-moments", "particles_to_moments", section: "kinetic-distribution")

// ------------------------------------------------ board (d) fluxes through a phase-space cell
#animation-page("phase-space-box", "phase_space_box", section: "kinetic-boltzmann")
#board(board-box, "kinetic-boltzmann", [Particle balance of a phase-space cell])
#board(board-f-sketches, "kinetic-boltzmann", [Streaming, force and collisions acting on f])
#animation-page("phase-space-blob-vlasov", "phase_space_blob_vlasov", section: "kinetic-boltzmann")
#animation-page("phase-space-blob-bgk", "phase_space_blob_bgk", section: "kinetic-boltzmann")
#animation-page("hard-sphere-relaxation", "hard_sphere_relaxation", section: "kinetic-boltzmann")

// ------------------------------------------------ board (e) convective derivative
#animation-page("euler-lagrange", "euler_lagrange", section: "kinetic-derivatives")
#board(board-convective, "kinetic-derivatives", [Convective derivative])

// ------------------------------------------------ board (f) conservative and convective form
#board(board-forms, "kinetic-boltzmann", [Conservative and convective Boltzmann equation])
#animation-page("phase-space-advection", "phase_space_advection", section: "kinetic-derivatives")

// ------------------------------------------------ board summary (a)-(f)
#page(margin: 10mm, foreground: page-number)[
  #repeat-marker
  #present-page(title: [Kinetic theory summary], section: none)
  #board-summary
]

// ------------------------------------------------ 1 Lagrange and Euler
#slide(section: "kinetic-derivatives", title: [Lagrangian and Eulerian descriptions])[
  #at(1, 12, y: -8mm, plot("flow_lagrange_euler", columns: 12))
  #at(1, 6, y: 125mm, align(center)[#note[Lagrange: follow a parcel] \ $dot(bold(x)) = bold(u)(bold(x), t), quad bold(x)(0) = bold(x)_0$])
  #at(7, 6, y: 125mm, align(center)[#note[Euler: fields at fixed $bold(x)$] \ $bold(u)(bold(x), t), quad g(bold(x), t)$ #h(4mm) #note[steady: $pdv(bold(u), t) = 0$]])
  #symbols[$bold(u)$ flow velocity · $bold(x)_0$ start · $g$ carried quantity · $bold(u) = (sin pi x cos pi y, -cos pi x sin pi y)$ · dots: equal time steps]
]

// ------------------------------------------------ 2 advection operator
#build(3, slide(section: "kinetic-derivatives", title: [Advection operator])[
  #at(1, 12, y: 0mm, plot("advection_probe", columns: 12))
  #at(1, 12, y: 106mm, formula-rows(gap: 7mm,
    ([along the parcel], $dv(, t) g(bold(x)(t), t) = pdv(g, t) + bold(u) dot grad g equiv (#D g)/(#D t)$),
    ([carried unchanged], $(#D g)/(#D t) = 0 quad => quad pdv(g, t) = - bold(u) dot grad g$),
  ))
  #symbols[bump $g(x, t) = g_0(x - u t)$, $u$ constant · $x_p$ fixed probe · $#D \/ #D t = partial_t + bold(u) dot grad$ advection operator]
])

// ------------------------------------------------ 3 volume under a flow
#slide(section: "kinetic-derivatives", title: [Volume carried by a flow])[
  #at(1, 12, y: -6mm, plot("volume_flow", columns: 12))
  #at(1, 12, y: 128mm, align(center)[numbers: area $A(t) \/ A(0)$ of the same parcels #h(6mm) #note[grey, blue, orange: increasing $t$]])
  #symbols[left: cellular flow, $t = 0, 0.6, 1.2$ · right: $bold(u) = (0.6 sin pi x, 0)$, $t = 0, 0.9, 2.2$ · areas from the computed boundary]
]

// ------------------------------------------------ 4 Liouville, after Arnold
#build(6, slide(section: "kinetic-derivatives", title: [Volume change of a flow])[
  #at(1, 12, y: 0mm, formula-rows(gap: 7mm,
    ([flow map], $g^t: bold(x)_0 |-> bold(x)(t), quad D(t) = g^t D(0)$),
    ([volume], $V(t) = integral_(D(0)) det (partial bold(x)) / (partial bold(x)_0) dif^n x_0$),
    ([short time], $(partial bold(x)) / (partial bold(x)_0) = I + t A + O(t^2), quad A = (partial bold(u)) / (partial bold(x))$),
    ([determinant], $det(I + t A) = 1 + t tr A + O(t^2), quad tr A = div bold(u)$),
    ([rate], $dv(V, t) = integral_(D(t)) div bold(u) dif^n x$),
  ))
  #at(2, 10, y: 100mm, reveal(6, result-box($div bold(u) = 0 quad <=> quad V(t) = V(0) "for every" D$,
    [divergence-free flow: incompressible])))
  #at(1, 12, y: 146mm, text(size: 12pt, fill: muted, arnold))
])

// ------------------------------------------------ 5 distribution function
#slide(section: "kinetic-distribution", title: [Distribution function])[
  #at(1, 12, y: -4mm, plot("distribution_cells", columns: 12))
  #at(1, 12, y: 126mm, align(center)[$dif N = f(bold(r), bold(v), t) dif^3 r dif^3 v$ #h(14mm) $n(bold(r), t) = integral f dif^3 v$])
  #symbols[3000 sampled particles, $n(x) prop 1 + 0.6 sin 2 pi x$, Maxwellian in $v$ · $Delta N approx f Delta x Delta v$ · margins: histograms and exact curves]
]

// ------------------------------------------------ 6 phase-space flow
#slide(section: "kinetic-derivatives", title: [Flow in phase space])[
  #at(1, 12, y: -6mm, plot("phase_space_flow", columns: 12))
  #at(1, 6, y: 119mm, align(center)[#note[free streaming] #h(3mm) $dot(x) = v, quad dot(v) = 0$])
  #at(7, 6, y: 119mm, align(center)[#note[$bold(E) perp bold(B)$, ion] #h(3mm) $dot(bold(v)) = q/m (bold(E) + bold(v) times bold(B))$])
  #at(1, 12, y: 133mm, align(center)[$bold(z) = (bold(r), bold(v)), quad dot(bold(z)) = (bold(v), bold(a)), quad div_bold(z) dot(bold(z)) = div_bold(r) bold(v) + div_bold(v) bold(a) = 0$])
  #symbols[numbers: phase-space area relative to $t = 0$ · $bold(v)_E = bold(E) times bold(B) \/ B^2$ · $div_bold(v) (bold(v) times bold(B)) = 0$]
]

// ------------------------------------------------ 7 external fields only
#slide(section: "kinetic-boltzmann", title: [Non-interacting particles in a given field])[
  #at(1, 12, y: -4mm, plot("vlasov_well", columns: 12))
  #at(1, 12, y: 132mm, align(center)[$f(bold(z), t) = f_0 (bold(z)_0 (bold(z), t))$ #h(6mm) #note[$bold(z)_0$: start of the orbit through $bold(z)$ at $t$]])
  #symbols[pendulum well $dot(x) = v$, $dot(v) = -omega_0^2 sin x$ · dashed: separatrix · $f_0$ Gaussian · $n = integral f dif v$]
]

// ------------------------------------------------ 8 Vlasov, given fields
#build(4, slide(section: "kinetic-boltzmann", title: [Vlasov equation for given fields])[
  #at(1, 12, y: 0mm, formula-rows(gap: 8mm,
    ([particle number], $pdv(f, t) + div_bold(z) (f dot(bold(z))) = 0$),
    ([product rule], $div_bold(z) (f dot(bold(z))) = dot(bold(z)) dot grad_bold(z) f + f div_bold(z) dot(bold(z)), quad div_bold(z) dot(bold(z)) = 0$),
    ([along orbits], $(#D f)/(#D t) = pdv(f, t) + bold(v) dot grad f + bold(a) dot pdv(f, bold(v)) = 0$),
  ))
  #at(1, 12, y: 92mm, reveal(4, result-box($pdv(f, t) + bold(v) dot grad f + q/m (bold(E) + bold(v) times bold(B)) dot pdv(f, bold(v)) = 0$,
    [$bold(E)$, $bold(B)$ given: $f$ constant along each orbit])))
])

// ------------------------------------------------ 9 delta peaks
#build(3, slide(section: "kinetic-distribution", title: [Many particles as delta peaks])[
  #at(1, 12, y: 6mm, formula-rows(gap: 12mm,
    ([Klimontovich], $N(bold(z), t) = sum_(i = 1)^N delta(bold(z) - bold(z)_i (t))$),
    ([each peak on its orbit], $pdv(N, t) + dot(bold(z)) dot grad_bold(z) N = 0$),
    ([smoothing], $f_h = K_h * N = integral K_h (bold(z) - bold(z)') N(bold(z)', t) dif bold(z)'$),
  ))
  #symbols[$bold(z)_i (t)$ orbit of particle $i$ · $K_h$ kernel of width $h$, $integral K_h = 1$ · given fields: same equation as for $f$]
])
#animation-page("kernel-smoothing", "kernel_smoothing", section: "kinetic-distribution", loop: false)
#animation-page("kernel-width", "kernel_width", section: "kinetic-distribution", loop: false)

// ------------------------------------------------ 10 smoothing vs advection
#slide(section: "kinetic-boltzmann", title: [Smoothing and advection])[
  #at(1, 12, y: 0mm, plot("smoothing_advection", columns: 12))
  #at(1, 12, y: 108mm, align(center)[advect the peaks, then smooth #h(4mm) $K_h * N(t) approx f(t)$ #h(4mm) advect $f$])
  #symbols[same well and $f_0$ as before, $omega_0 t = 8$ · Gaussian $K_h$ in $(x, v)$ · filaments thinner than $h$ blur · noise $prop N_h^(-1\/2)$]
]

// ------------------------------------------------ 11 many-particle marginal
#build(4, slide(section: "kinetic-boltzmann", title: [Many-particle distribution and its marginal])[
  #at(1, 6, y: -4mm, plot("pair_marginal", columns: 6))
  #at(7, 6, y: 4mm, formula-rows(gap: 10mm,
    ([$N$ particles], $F_N (bold(z)_1, dots, bold(z)_N, t)$),
    ([Liouville], $pdv(F_N, t) + sum_i dot(bold(z))_i dot grad_(bold(z)_i) F_N = 0$),
    ([marginal], $f_1 (bold(z)_1) = N integral F_N dif bold(z)_2 dots dif bold(z)_N$),
    ([uncorrelated], $F_N = product_i f_1 (bold(z)_i) \/ N$),
  ))
  #symbols[$F_N$ probability density on the $6 N$-dimensional phase space · figure: $N = 2$ on a periodic line, $F_2 = 1$ and $F_2 = 1 + c(x_1 - x_2)$: same $f_1$]
])

// ------------------------------------------------ 12 interactions in the marginal
#build(4, slide(section: "kinetic-boltzmann", title: [Interactions: mean field and collisions])[
  #at(1, 12, y: 0mm, formula-rows(gap: 9mm,
    ([pair forces], $dot(bold(v))_i = bold(a)_"ext" (bold(r)_i) + sum_(j != i) bold(a)_(i j) (bold(r)_i, bold(r)_j)$),
    ([marginal of Liouville], $pdv(f_1, t) + bold(v)_1 dot grad_1 f_1 + bold(a)_"ext" dot pdv(f_1, bold(v)_1) = - integral bold(a)_12 dot pdv(f_2, bold(v)_1) dif bold(z)_2$),
    ([split], $f_2 (bold(z)_1, bold(z)_2) = f_1 (bold(z)_1) f_1 (bold(z)_2) + g_12$),
  ))
  #at(1, 12, y: 84mm, reveal(4, grid(columns: (1fr, 1fr), column-gutter: 8mm,
    result-box($f_1 f_1: quad chevron.l bold(a) chevron.r$, [mean field: self-consistent $bold(E)$, $bold(B)$]),
    result-box($g_12: quad C[f]$, [correlations: collisions]))))
  #symbols[$bold(a)_(i j)$ acceleration of $i$ by $j$ · $f_2 = N(N - 1) integral F_N dif bold(z)_3 dots dif bold(z)_N$ · $chevron.l bold(a) chevron.r = integral bold(a)_12 f_1 (bold(z)_2) dif bold(z)_2$ · $g_12$ pair correlation]
])

// ------------------------------------------------ 13 mean free path
#slide(section: "kinetic-collisions", title: [Mean free path])[
  #at(1, 12, y: -6mm, plot("free_paths", columns: 12))
  #at(1, 12, y: 124mm, align(center)[$dv(S, ell) = - n sigma S$ #h(8mm) $S = e^(-ell \/ lambda_"mfp"), quad lambda_"mfp" = 1/(n sigma)$ #h(8mm) $nu = v / lambda_"mfp"$])
  #symbols[$S(ell)$ probability to fly $ell$ without collision · $n$ target density · $sigma$ cross section (2D disks: $sigma = 2 a$) · 3000 rays among random disks]
]

// ------------------------------------------------ 14 Coulomb collisions
#slide(section: "kinetic-collisions", title: [Coulomb collisions])[
  #at(1, 12, y: -6mm, plot("coulomb_orbits", columns: 12))
  #at(1, 12, y: 122mm, align(center)[$m_r v^2 b_90 = abs(q_a q_b) / (4 pi epsilon_0)$ #h(6mm) $tan chi/2 = b_90/b$ #h(6mm)
    $chevron.l chi^2 chevron.r prop integral_(b_"min")^(lambda_D) (b_90/b)^2 b dif b prop ln Lambda, quad ln Lambda = ln lambda_D / b_"min"$])
  #at(1, 12, y: 146mm, text(size: 12pt, fill: muted)[$b$ impact parameter · $chi$ deflection · $m_r$ reduced mass · dots: computed orbits · #link("https://doi.org/10.1080/14786440508637080")[E. Rutherford, Phil. Mag. 21, 669 (1911)]])
]

// ------------------------------------------------ 15 collisionality
#slide(section: "kinetic-collisions", title: [Collision frequency and collisionality])[
  #at(1, 12, y: -6mm, plot("collisionality", columns: 12))
  #at(1, 12, y: 128mm, align(center)[$nu_(e i) prop (n_e e^4 ln Lambda) / (epsilon_0^2 m_e^2 v^3)$ #h(10mm) $K_n = lambda_"mfp" / L$ #h(10mm) $nu tau$])
  #symbols[$lambda_"mfp" = v_"th" \/ nu_(e i)$, $v_"th" = sqrt(2 k_B T_e \/ m_e)$ · $nu_(e i)$ and $ln Lambda$: NRL Plasma Formulary (2019) · $L$, $tau$ length and time of interest]
]

// ------------------------------------------------ 16 Boltzmann equation
#build(3, slide(section: "kinetic-boltzmann", title: [Boltzmann equation])[
  #at(1, 12, y: 0mm, result-box($pdv(f_s, t) + bold(v) dot grad f_s + q_s/m_s (bold(E) + bold(v) times bold(B)) dot pdv(f_s, bold(v)) = C_s [f]$,
    [$bold(E)$, $bold(B)$: external plus mean field · $C_s$: collisions]))
  #at(1, 12, y: 60mm, formula-rows(gap: 10mm,
    ([$nu tau << 1$], [$C_s -> 0$: #h(2mm) Vlasov]),
    ([$lambda_"mfp" << L$], [$C_s$ dominates: #h(2mm) $f_s ->$ local Maxwellian, fluid]),
  ))
])
