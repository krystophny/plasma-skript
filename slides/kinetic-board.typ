// Deck-only board drawings for chapter 6 (kinetic theory): pictures, formulas
// and names for the whiteboard route through exam question 3 (a)-(f). Each
// board-* value is (steps, k => canvas body at build step k).
#import "@preview/cetz:0.3.4"
#import "theme.typ": ink, muted

#let faint = rgb("#c3c9d1")
#let blue = rgb("#0072B2")
#let verm = rgb("#D55E00")
#let green = rgb("#009E73")
#let orange = rgb("#E69F00")
#let purple = rgb("#CC79A7")

#let W = 27.7
#let H = 19.0
#let P = json("kinetic-board-points.json")

#let nm(s) = text(size: 15pt, fill: muted, s)
#let fm(eq, name) = box(stack(dir: ttb, spacing: 9pt, eq, nm(name)))
#let boxed(body, c: blue) = box(stroke: 1.2pt + c, inset: 9pt, radius: 2pt, body)
#let arr(c) = (end: "stealth", fill: c, scale: 1.3)
#let st(c, w: 1.4pt, dash: none) = (paint: c, thickness: w, dash: dash)

// Canvas of one board at step k, in the board type sizes (formulas in
// display style).
#let board-canvas(spec, k) = {
  set text(size: 22pt)
  show math.equation: set text(size: 25pt)
  show math.equation.where(block: true): set block(above: 0pt, below: 0pt)
  show math.equation.where(block: false): it => box(math.equation(block: true, it.body))
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((0, 0), (W, H), stroke: none)
    (spec.at(1))(k)
  })
}

// ---------------------------------------------------------------- (a)

#let board-orbits-range = (4, k => {
  import cetz.draw: *
  // potentials
  let ox = 1.2
  let oy = 13.2
  let hv = 5.0
  line((ox, oy), (ox + 11, oy), stroke: st(ink), mark: arr(ink))
  line((ox, oy - 0.3), (ox, oy + hv + 0.3), stroke: st(ink), mark: arr(ink))
  content((ox + 11.2, oy), $r$, anchor: "west")
  content((ox - 0.2, oy + hv + 0.2), $V$, anchor: "east")
  let d = 2.0
  rect((ox, oy), (ox + d, oy + hv), fill: blue.transparentize(80%), stroke: none)
  line((ox + d, oy + hv), (ox + d, oy), (ox + 10.5, oy), stroke: st(blue, w: 2.6pt))
  content((ox + d, oy - 0.5), $d$)
  content((ox + 6.5, oy + 3.5), nm[hard sphere])

  let qx = 15.0
  line((qx, oy), (qx + 11.5, oy), stroke: st(ink), mark: arr(ink))
  line((qx, oy - 0.3), (qx, oy + hv + 0.3), stroke: st(ink), mark: arr(ink))
  content((qx + 11.7, oy), $r$, anchor: "west")
  content((qx - 0.2, oy + hv + 0.2), $V$, anchor: "east")
  let ld = 3.5
  let cou = range(0, 101).map(i => {
    let r = 0.45 + i * 0.1
    (qx + r, oy + calc.min(hv - 0.2, 2.0 / r))
  })
  let scr = range(0, 101).map(i => {
    let r = 0.45 + i * 0.1
    (qx + r, oy + calc.min(hv - 0.2, 2.0 / r * calc.exp(-r / ld)))
  })
  line(..cou, stroke: st(muted, dash: "dashed"))
  line(..scr, stroke: st(verm, w: 2.6pt))
  line((qx + ld, oy - 0.15), (qx + ld, oy + 0.15), stroke: st(ink))
  content((qx + ld, oy - 0.55), $lambda_upright(D)$)
  content((qx + 7.5, oy + 1.0), nm[$1 slash r$ Coulomb])
  content((qx + 7.0, oy + 3.5), nm[Debye-screened Coulomb])

  if k >= 2 {
    let c = (4.6, 9.4)
    for p in P.gas {
      circle((c.at(0) + p.at(0) * 1.3, c.at(1) + p.at(1) * 1.2), radius: 0.2,
        fill: faint, stroke: st(muted, w: 0.8pt))
    }
    circle(c, radius: 0.2, fill: blue, stroke: none)
    content((8.2, 9.4), $d << n^(-1 slash 3)$, anchor: "west")
    let cp = (18.2, 9.4)
    let R = 2.8
    circle(cp, radius: R, fill: verm.transparentize(90%), stroke: st(verm, dash: "dashed"))
    for (i, p) in P.plasma.enumerate() {
      let q = (cp.at(0) + p.at(0) * R, cp.at(1) + p.at(1) * R)
      circle(q, radius: 0.07, fill: if calc.rem(i, 2) == 0 { verm } else { blue }, stroke: none)
    }
    circle(cp, radius: 0.15, fill: ink, stroke: none)
    line(cp, (cp.at(0) + R, cp.at(1)), stroke: st(ink, w: 1.8pt), mark: arr(ink))
    content((cp.at(0) + R / 2, cp.at(1) + 0.5), $lambda_upright(D)$)
    content((cp.at(0) + R + 0.5, cp.at(1)), fm($N_upright(D) = n lambda_upright(D)^3 >> 1$, [plasma parameter]), anchor: "west")
  }
  if k >= 3 {
    content((1.2, 4.6), fm($Delta theta tilde 1$, [rare binary hard collisions]), anchor: "west")
    content((15.0, 4.6), fm($sum_i Delta theta_i^2 tilde 1$, [many simultaneous small-angle deflections]), anchor: "west")
  }
  if k >= 4 {
    content((1.2, 1.4), fm($nu = n sigma v, quad sigma = pi d^2$, [collision frequency]), anchor: "west")
    content((15.0, 1.4), fm($nu_(e i) prop (n_e e^4 ln Lambda)/(epsilon_0^2 m_e^(1 slash 2) T_e^(3 slash 2))$, [electron–ion collision frequency]), anchor: "west")
  }
})


// ---------------------------------------------------------------- (b)
#let board-mean-free-path = (5, k => {
  import cetz.draw: *
  let sx = 1.95
  let sy = 1.4
  let y0 = 9.0
  let tx(p) = (0.4 + p.at(0) * sx, y0 + p.at(1) * sy)
  let ya = y0 + 3.0 * sy
  let a = 0.62
  let x0 = 1.2
  let x1 = 15.0
  for p in P.targets { circle(tx(p), radius: 0.09, fill: muted, stroke: none) }
  circle((x0, ya), radius: 0.16, fill: green, stroke: none)
  line((x0 + 0.3, ya), (x0 + 2.2, ya), stroke: st(green, w: 2pt), mark: arr(green))
  content((x0 + 2.4, ya + 0.35), $bold(v)$, anchor: "west")
  if k >= 2 {
    rect((x0, ya - a), (x1, ya + a), fill: orange.transparentize(78%), stroke: none)
    line((x0, ya + a), (x1, ya + a), stroke: st(orange))
    line((x0, ya - a), (x1, ya - a), stroke: st(orange))
    circle((x0, ya), radius: (0.25, a), fill: orange.transparentize(40%), stroke: st(orange))
    circle((x1, ya), radius: (0.25, a), stroke: st(orange, dash: "dashed"))
    line((x0, ya), (x0, ya + a), stroke: st(ink))
    content((x0 - 0.15, ya + a / 2), $a$, anchor: "east")
    content((x0 - 0.5, ya - 1.2), fm($sigma = pi a^2$, [cross-section]), anchor: "north-west")
  }
  if k >= 3 {
    circle((x1 - 0.5, ya + 0.25), radius: 0.13, fill: verm, stroke: none)
    line((x0, ya - a - 0.5), (x1, ya - a - 0.5), stroke: st(ink), mark: (start: "stealth", end: "stealth", fill: ink))
    content(((x0 + x1) / 2, ya - a - 0.95), $lambda_"mfp"$)
    content((17.2, ya - 0.1), $n sigma lambda_"mfp" = 1$, anchor: "west")
  }
  if k >= 4 {
    content((1.0, 6.6), boxed(fm($lambda_"mfp" = 1/(n sigma)$, [mean free path])), anchor: "west")
    content((1.0, 3.5), fm($nu = v / lambda_"mfp" = n sigma v$, [collision frequency]), anchor: "west")
    content((1.0, 1.0), fm($tau = 1 / nu$, [collision time]), anchor: "west")
  }
  if k >= 5 {
    let ox = 17.0
    let oy = 0.8
    line((ox, oy), (ox + 9.5, oy), stroke: st(ink), mark: arr(ink))
    line((ox, oy), (ox, oy + 5.6), stroke: st(ink), mark: arr(ink))
    content((ox + 9.7, oy), $ell$, anchor: "west")
    content((ox - 0.2, oy + 5.4), $S$, anchor: "east")
    let pts = range(0, 91).map(i => (ox + i * 0.1, oy + 5 * calc.exp(-i * 0.1 / 2.2)))
    line(..pts, stroke: st(blue, w: 2.4pt))
    line((ox + 2.2, oy), (ox + 2.2, oy + 5 / calc.e), stroke: st(muted, dash: "dashed"))
    content((ox + 2.2, oy - 0.45), $lambda_"mfp"$)
    content((ox - 0.2, oy + 5), $1$, anchor: "east")
    content((ox + 3.2, oy + 4.2), fm($(dif S)/(dif ell) = -n sigma S$, []), anchor: "west")
    content((ox + 3.2, oy + 2.4), fm($S = e^(-ell slash lambda_"mfp")$, [survival probability]), anchor: "west")
    content((9.8, 3.5), $chevron.l ell chevron.r = lambda_"mfp"$, anchor: "west")
  }
})


#let board-coulomb-mfp = (3, k => {
  import cetz.draw: *
  // Coulomb cross-section: b90 disk inside the Debye circle
  let c = (5.0, 13.2)
  circle(c, radius: 4.6, stroke: st(verm, dash: "dashed"), fill: verm.transparentize(94%))
  circle(c, radius: 1.0, fill: blue.transparentize(60%), stroke: st(blue))
  circle(c, radius: 0.12, fill: ink, stroke: none)
  line(c, (c.at(0) + 1.0, c.at(1)), stroke: st(ink))
  content((c.at(0) + 0.5, c.at(1) + 0.35), $b_90$)
  line(c, (c.at(0) - 3.25, c.at(1) - 3.25), stroke: st(ink), mark: arr(ink))
  content((c.at(0) - 2.3, c.at(1) - 1.4), $lambda_upright(D)$)
  content((11.0, 17.4), fm($b_90 = (|q_a q_b|)/(4 pi epsilon_0 m_r v^2)$, [90° impact parameter]), anchor: "west")
  content((11.0, 14.7), fm($ln Lambda = ln lambda_upright(D)/b_90$, [Coulomb logarithm]), anchor: "west")
  content((11.0, 11.8), boxed(fm($sigma_upright(C) approx pi b_90^2 ln Lambda prop (ln Lambda)/v^4$, [Coulomb cross-section])), anchor: "west")
  if k >= 2 {
    let ox = 1.0
    let oy = 0.8
    line((ox, oy), (ox + 9.5, oy), stroke: st(ink), mark: arr(ink))
    line((ox, oy), (ox, oy + 5.8), stroke: st(ink), mark: arr(ink))
    content((ox + 9.7, oy), $log T$, anchor: "west")
    content((ox + 0.3, oy + 5.6), $log lambda_"mfp"$, anchor: "west")
    line((ox + 0.3, oy + 1.6), (ox + 9, oy + 1.6), stroke: st(blue, w: 2.4pt))
    content((ox + 9, oy + 2.0), nm[gas], anchor: "east")
    line((ox + 2.0, oy + 0.2), (ox + 4.8, oy + 5.8), stroke: st(verm, w: 2.4pt))
    content((ox + 5.0, oy + 4.3), nm[plasma], anchor: "west")
    content((11.0, 8.3), boxed(fm($lambda_"mfp" = 1/(n sigma_upright(C)) prop T^2/(n ln Lambda)$, [mean free path in a plasma]), c: verm), anchor: "west")
  }
  if k >= 3 {
    content((11.0, 5.0), fm($"Kn" = lambda_"mfp" / L$, [Knudsen number]), anchor: "west")
    content((16.2, 5.0), table(columns: 3, stroke: none, align: (left, right, right), inset: 4pt,
      text(size: 15pt, fill: muted)[], $lambda_"mfp"$, $"Kn"$,
      text(size: 15pt, fill: muted)[air, 300 K, 1 bar], $70 "nm"$, $<< 1$,
      text(size: 15pt, fill: muted)[tokamak, 10 keV, $10^20 "m"^(-3)$], $10 "km"$, $>> 1$,
    ), anchor: "west")
  }
})

// ---------------------------------------------------------------- (c)
#let board-distribution = (4, k => {
  import cetz.draw: *
  let X0 = 1.0
  let X1 = 12.0
  let Y0 = 2.0
  let Y1 = 12.0
  let mx(x) = X0 + x * (X1 - X0)
  let my(v) = Y0 + (v + 3) / 6 * (Y1 - Y0)
  line((X0, Y0), (X1 + 0.4, Y0), stroke: st(ink), mark: arr(ink))
  line((X0, Y0), (X0, Y1 + 0.4), stroke: st(ink), mark: arr(ink))
  content((X1 + 0.6, Y0), $x$, anchor: "west")
  content((X0 - 0.2, Y1 + 0.3), $v$, anchor: "east")
  let bx = (0.22, 0.32)
  let bv = (0.1, 0.9)
  let n-in = 0
  for (i, x) in P.x.enumerate() {
    let v = P.v.at(i)
    let inside = x > bx.at(0) and x < bx.at(1) and v > bv.at(0) and v < bv.at(1)
    if inside { n-in += 1 }
    let c = if k >= 2 and inside { verm } else { blue }
    circle((mx(x), my(v)), radius: if k >= 2 and inside { 0.08 } else { 0.05 }, fill: c, stroke: none)
  }
  if k >= 2 {
    rect((mx(bx.at(0)), my(bv.at(0))), (mx(bx.at(1)), my(bv.at(1))), stroke: st(verm, w: 2pt))
    content(((mx(bx.at(0)) + mx(bx.at(1))) / 2, my(bv.at(0)) - 0.45), $Delta x$)
    content((mx(bx.at(1)) + 0.15, (my(bv.at(0)) + my(bv.at(1))) / 2), $Delta v$, anchor: "west")
    content((mx(bx.at(0)) - 0.2, my(bv.at(1)) + 0.5), text(fill: verm)[$Delta N = #n-in$], anchor: "south-west")
  }
  if k >= 3 {
    content((16.4, 17.2), boxed(fm($dif N = f(bold(r), bold(v), t) thin dif^3 r thin dif^3 v$, [distribution function])), anchor: "west")
    content((16.4, 14.9), fm($[f] = upright(s)^3 thin upright(m)^(-6)$, []), anchor: "west")
    content((16.4, 13.1), fm($bold(z) = (bold(r), bold(v)) in RR^6$, [phase space]), anchor: "west")
  }
  if k >= 4 {
    // marginals
    let nx = range(0, 101).map(i => (mx(i / 100), Y1 + 0.9 + 1.6 * (1 + 0.6 * calc.sin(2 * calc.pi * i / 100)) / 1.6))
    line(..nx, stroke: st(green, w: 2.4pt))
    content((X1 + 0.2, Y1 + 2.2), $n(x)$, anchor: "west")
    let fv = range(0, 121).map(i => {
      let v = -3 + i * 0.05
      (X1 + 0.6 + 2.6 * calc.exp(-v * v / 2), my(v))
    })
    line(..fv, stroke: st(purple, w: 2.4pt))
    content((X1 + 2.2, Y1 - 1.6), $f(v)$, anchor: "west")
    content((16.4, 10.5), fm($n(bold(r), t) = integral f thin dif^3 v$, [density]), anchor: "west")
    content((16.4, 7.5), fm($integral.double f thin dif^3 r thin dif^3 v = N$, [particle number]), anchor: "west")
    content((16.4, 4.2), fm($f_upright(M) = n/(pi^(3 slash 2) v_"th"^3) e^(-|bold(v) - bold(u)|^2 slash v_"th"^2)$, [Maxwellian]), anchor: "west")
    content((16.4, 1.4), fm($v_"th" = sqrt((2 k_upright(B) T)/m)$, [thermal speed]), anchor: "west")
  }
})


// ---------------------------------------------------------------- (d)

#let board-box = (8, k => {
  import cetz.draw: *
  let ox = 0.8
  let oy = 0.8
  let (bx0, bx1, by0, by1) = (3.8, 8.6, 5.6, 10.4)
  let vdt = 1.4
  let adt = 1.2
  line((ox, oy), (10.8, oy), stroke: st(ink), mark: arr(ink))
  line((ox, oy), (ox, 17.6), stroke: st(ink), mark: arr(ink))
  content((11.0, oy), $x$, anchor: "west")
  content((ox - 0.2, 17.4), $v$, anchor: "east")
  for (xx, l) in ((bx0, $x$), (bx1, $x + dif x$)) {
    line((xx, oy), (xx, by0), stroke: st(faint, dash: "dashed"))
    content((xx, oy - 0.45), l)
  }
  for (yy, l) in ((by0, $v$), (by1, $v + dif v$)) {
    line((ox, yy), (bx0, yy), stroke: st(faint, dash: "dashed"))
    content((ox - 0.15, yy), l, anchor: "east")
  }
  if k >= 3 {
    rect((bx0 - vdt, by0), (bx0, by1), fill: green.transparentize(75%), stroke: none)
    rect((bx1 - vdt, by0), (bx1, by1), fill: verm.transparentize(75%), stroke: none)
    for yy in (by0 + 1.2, by0 + 2.7, by0 + 4.2) {
      line((bx0 - vdt - 0.6, yy), (bx0 + 0.6, yy), stroke: st(green, w: 2pt), mark: arr(green))
      line((bx1 - 0.6, yy), (bx1 + 1.0, yy), stroke: st(verm, w: 2pt), mark: arr(verm))
    }
    line((bx0 - vdt, by1 + 0.3), (bx0, by1 + 0.3), stroke: st(ink), mark: (start: "stealth", end: "stealth", fill: ink, scale: 0.8))
    content((bx0 - vdt / 2, by1 + 0.7), $v thin dif t$)
  }
  if k >= 4 {
    rect((bx0, by0 - adt), (bx1, by0), fill: green.transparentize(75%), stroke: none)
    rect((bx0, by1 - adt), (bx1, by1), fill: verm.transparentize(75%), stroke: none)
    for xx in (bx0 + 1.4, bx0 + 2.7, bx0 + 4.0) {
      line((xx, by0 - adt - 0.5), (xx, by0 + 0.5), stroke: st(green, w: 2pt), mark: arr(green))
      line((xx, by1 - 0.5), (xx, by1 + 0.9), stroke: st(verm, w: 2pt), mark: arr(verm))
    }
    line((bx1 + 0.3, by0 - adt), (bx1 + 0.3, by0), stroke: st(ink), mark: (start: "stealth", end: "stealth", fill: ink, scale: 0.8))
    content((bx1 + 0.5, by0 - adt / 2), $a thin dif t$, anchor: "west")
  }
  rect((bx0, by0), (bx1, by1), stroke: st(ink, w: 2.4pt))
  let mxb = (bx0 + bx1) / 2
  let myb = (by0 + by1) / 2
  let sides = (((mxb, by0 + 0.55), [1]), ((mxb, by1 - 0.55), [2]), ((bx0 + 0.55, myb), [3]), ((bx1 - 0.55, myb), [4]))
  for (p, l) in sides {
    circle(p, radius: 0.36, fill: white, stroke: st(ink, w: 1pt))
    content(p, text(size: 16pt, l))
  }
  if k >= 2 {
    content((1.2, 16.4), $dot(x) = v, quad dot(v) = a = F/m$, anchor: "west")
  }
  if k >= 5 {
    let cc = purple
    line((bx0 + 2.0, by1 + 2.6), (bx0 + 2.0, by0 + 3.2), stroke: st(cc, w: 2pt, dash: "dashed"), mark: arr(cc))
    line((bx0 + 3.4, by0 + 1.2), (bx0 + 3.4, by0 - 2.6), stroke: st(cc, w: 2pt, dash: "dashed"), mark: arr(cc))
  }
  // fluxes, right column
  let L = 11.8
  if k >= 3 {
    content((L, 18.0), [#text(fill: green)[3] $+ f(x, v) thin v thin dif v thin dif t$], anchor: "west")
    content((L, 16.7), [#text(fill: verm)[4] $- f(x + dif x, v) thin v thin dif v thin dif t$], anchor: "west")
  }
  if k >= 4 {
    content((L, 15.4), [#text(fill: green)[1] $+ f(x, v) thin a(x, v) thin dif x thin dif t$], anchor: "west")
    content((L, 14.1), [#text(fill: verm)[2] $- f(x, v + dif v) thin a(x, v + dif v) thin dif x thin dif t$], anchor: "west")
  }
  if k >= 5 {
    content((L, 12.6), [#text(fill: purple)[C] $+ (partial f slash partial t)_upright(c) thin dif x thin dif v thin dif t$], anchor: "west")
  }
  if k >= 6 {
    line((L, 11.6), (27.4, 11.6), stroke: st(muted, w: 0.8pt))
    content((L, 10.5), $partial/(partial t) (f thin dif x thin dif v) thin dif t = 1 + 2 + 3 + 4 + upright(C)$, anchor: "west")
  }
  if k >= 7 {
    content((L, 8.3), $f(x + dif x) v - f(x) v approx (partial (v f))/(partial x) dif x$, anchor: "west")
    content((L, 5.6), boxed(fm($(partial f)/(partial t) + (partial (v f))/(partial x) + (partial (a f))/(partial v) = ((partial f)/(partial t))_upright(c)$, [1D])), anchor: "west")
  }
  if k >= 8 {
    content((L, 2.4), boxed(fm($(partial f)/(partial t) + nabla_bold(r) dot (bold(v) f) + nabla_bold(v) dot (bold(a) f) = C[f]$, [Boltzmann equation, conservative form]), c: verm), anchor: "west")
  }
})

#let board-f-sketches = (4, k => {
  import cetz.draw: *
  // four panels with identical axes: start, free streaming, force, collisions
  let panel(ox, lab) = {
    line((ox, 8.0), (ox + 5.8, 8.0), stroke: st(ink), mark: arr(ink))
    line((ox + 0.3, 4.6), (ox + 0.3, 16.6), stroke: st(ink), mark: arr(ink))
    content((ox + 6.0, 8.0), $x$, anchor: "west")
    content((ox + 0.1, 16.4), $v$, anchor: "east")
    content((ox + 3.0, 17.6), lab)
  }
  let blob(cx, cv, rx, rv) = range(0, 61).map(i => {
    let t = i / 60 * 2 * calc.pi
    (cx + rx * calc.cos(t), cv + rv * calc.sin(t))
  })
  let base = blob(2.2, 11.0, 0.9, 1.3)
  let shear(pts, ox, t) = pts.map(p => (ox + p.at(0) + (p.at(1) - 8.0) * t, p.at(1)))
  let shift(pts, ox) = pts.map(p => (ox + p.at(0), p.at(1)))
  panel(0.0, $t = 0$)
  line(..shift(base, 0.0), close: true, fill: blue.transparentize(55%), stroke: st(blue, w: 2pt))
  content((3.0, 2.6), $f_0 (x, v)$)
  if k >= 2 {
    let o = 6.9
    panel(o, $a = 0$)
    line(..shift(base, o), close: true, stroke: st(faint, dash: "dashed"))
    line(..shear(base, o, 0.5), close: true, fill: blue.transparentize(55%), stroke: st(blue, w: 2pt))
    line((o + 1.6, 13.2), (o + 3.4, 13.2), stroke: st(ink), mark: arr(ink))
    line((o + 2.6, 9.0), (o + 3.2, 9.0), stroke: st(ink), mark: arr(ink))
    content((o + 3.0, 2.6), $f_0 (x - v t, v)$)
  }
  if k >= 3 {
    let o = 13.8
    panel(o, $bold(a) eq.not 0$)
    // harmonic well: rigid rotation about (3.1, 8.0) by 60 degrees clockwise
    let rot(pts, ang) = pts.map(p => {
      let dx = p.at(0) - 3.1
      let dv = p.at(1) - 8.0
      (o + 3.1 + dx * calc.cos(ang) + dv * calc.sin(ang), 8.0 - dx * calc.sin(ang) + dv * calc.cos(ang))
    })
    let r0 = calc.sqrt(0.9 * 0.9 + 3.0 * 3.0)
    circle((o + 3.1, 8.0), radius: 3.2, stroke: st(faint, dash: "dashed"))
    line(..shift(base, o), close: true, stroke: st(faint, dash: "dashed"))
    line(..rot(base, 60deg), close: true, fill: blue.transparentize(55%), stroke: st(blue, w: 2pt))
    content((o + 3.0, 2.6), $f_0 (bold(z)_0 (bold(z), t))$)
  }
  if k >= 4 {
    let o = 20.7
    panel(o, $C[f] eq.not 0$)
    line(..shift(base, o), close: true, stroke: st(faint, dash: "dashed"))
    // same mean velocity, spread in v grows towards the Maxwellian width
    for (s, tr) in ((3.6, 88%), (2.9, 80%), (2.2, 70%), (1.5, 58%)) {
      line(..blob(o + 2.2, 11.0, 0.95, s), close: true, fill: purple.transparentize(tr), stroke: none)
    }
    line((o + 1.5, 11.6), (o + 1.5, 8.4), stroke: st(purple, w: 2pt, dash: "dashed"), mark: arr(purple))
    line((o + 2.9, 10.4), (o + 2.9, 13.8), stroke: st(purple, w: 2pt, dash: "dashed"), mark: arr(purple))
    content((o + 3.0, 2.6), $f -> f_upright(M)$)
  }
  if k >= 2 { content((7.2, 0.6), fm($(dif f)/(dif t) = 0$, [along orbits]), anchor: "west") }
  if k >= 4 { content((20.8, 0.6), fm($(dif f)/(dif t) = C[f]$, []), anchor: "west") }
})


// ---------------------------------------------------------------- (e)

#let board-convective = (4, k => {
  import cetz.draw: *
  // streamlines of a steady flow with a bump
  for (i, y) in (5.0, 7.5, 10.0, 12.5, 15.0).enumerate() {
    let pts = range(0, 61).map(j => {
      let x = 0.6 + j * 0.2
      (x, y + 1.3 * calc.exp(-calc.pow((x - 6.6) / 2.2, 2)) * (1 - calc.abs(y - 10) / 8))
    })
    line(..pts, stroke: st(faint, w: 1.2pt), mark: (end: "stealth", fill: faint))
  }
  // parcel on the y = 10 streamline at equal time steps (slower in the bump)
  let ys(x) = 10.0 + 1.3 * calc.exp(-calc.pow((x - 6.6) / 2.2, 2))
  let xs = (1.2, 2.5, 3.7, 4.8, 5.8, 6.8, 7.9, 9.1, 10.4, 11.7)
  for (i, x) in xs.enumerate() {
    circle((x, ys(x)), radius: if i == 0 or i == xs.len() - 1 { 0.2 } else { 0.11 }, fill: green, stroke: none)
  }
  content((1.2, ys(1.2) - 0.6), $bold(x)_0$)
  content((11.7, ys(11.7) - 0.6), $bold(x)(t)$)
  content((14.0, 16.8), fm($dot(bold(x)) = bold(u)(bold(x), t), quad bold(x)(0) = bold(x)_0$, [Lagrange: follow the parcel]), anchor: "west")
  content((14.0, 14.4), $g(bold(x)(t), t)$, anchor: "west")
  if k >= 2 {
    rect((5.6, 5.9), (6.2, 6.5), fill: orange, stroke: st(ink, w: 1pt))
    content((6.6, 6.2), $bold(x)_upright(p)$, anchor: "west")
    content((14.0, 12.0), fm($g(bold(x)_upright(p), t), quad (partial g)/(partial t)$, [Euler: fixed point]), anchor: "west")
  }
  if k >= 3 {
    content((14.0, 8.6), boxed(fm($dif/(dif t) g(bold(x)(t), t) = (partial g)/(partial t) + bold(u) dot nabla g equiv (D g)/(D t)$, [convective derivative])), anchor: "west")
    content((1.0, 2.4), $(D g)/(D t) = 0 quad => quad (partial g)/(partial t) = - bold(u) dot nabla g$, anchor: "west")
  }
  if k >= 4 {
    content((14.0, 4.6), fm($bold(z) = (bold(r), bold(v)), quad dot(bold(z)) = (bold(v), bold(a))$, [phase space]), anchor: "west")
    content((14.0, 1.6), boxed(fm($D/(D t) = partial/(partial t) + bold(v) dot nabla_bold(r) + bold(a) dot nabla_bold(v)$, [convective derivative in phase space]), c: verm), anchor: "west")
  }
})

// ---------------------------------------------------------------- (f)
#let board-forms = (4, k => {
  import cetz.draw: *
  // flux icon: cell with in and out arrows
  rect((0.8, 15.2), (2.8, 17.2), stroke: st(ink, w: 1.8pt))
  line((-0.1, 16.2), (1.2, 16.2), stroke: st(green, w: 2pt), mark: arr(green))
  line((2.4, 16.2), (3.7, 16.2), stroke: st(verm, w: 2pt), mark: arr(verm))
  line((1.8, 14.3), (1.8, 15.6), stroke: st(green, w: 2pt), mark: arr(green))
  line((1.8, 16.8), (1.8, 18.1), stroke: st(verm, w: 2pt), mark: arr(verm))
  content((4.4, 16.2), boxed(fm($(partial f)/(partial t) + nabla_bold(r) dot (bold(v) f) + nabla_bold(v) dot (bold(a) f) = C[f]$, [Boltzmann equation, conservative form])), anchor: "west")
  if k >= 2 {
    content((1.0, 12.4), $nabla_bold(r) dot (bold(v) f) = bold(v) dot nabla_bold(r) f + f thin nabla_bold(r) dot bold(v), quad nabla_bold(r) dot bold(v) = 0$, anchor: "west")
    content((1.0, 10.2), $nabla_bold(v) dot (bold(a) f) = bold(a) dot nabla_bold(v) f + f thin nabla_bold(v) dot bold(a)$, anchor: "west")
    content((1.0, 8.0), $nabla_bold(v) dot bold(a) = q/m nabla_bold(v) dot (bold(E) + bold(v) times bold(B)) = q/m epsilon_(i j k) (partial v_j)/(partial v_i) B_k = 0$, anchor: "west")
    // v x B in the velocity plane: rotation, no sources
    let c = (24.0, 10.6)
    line((c.at(0) - 3.2, c.at(1)), (c.at(0) + 3.3, c.at(1)), stroke: st(muted), mark: arr(muted))
    line((c.at(0), c.at(1) - 3.2), (c.at(0), c.at(1) + 3.3), stroke: st(muted), mark: arr(muted))
    content((c.at(0) + 3.4, c.at(1)), $v_x$, anchor: "west")
    content((c.at(0) + 0.2, c.at(1) + 3.4), $v_y$, anchor: "west")
    for (r, nj) in ((1.3, 6), (2.6, 12)) {
      for j in range(0, nj) {
        let t = j * 360deg / nj
        let p = (c.at(0) + r * calc.cos(t), c.at(1) + r * calc.sin(t))
        let d = (0.3 * r * calc.sin(t), -0.3 * r * calc.cos(t))
        line(p, (p.at(0) + d.at(0), p.at(1) + d.at(1)), stroke: st(purple, w: 1.6pt), mark: (end: "stealth", fill: purple, scale: 0.7))
      }
    }
    circle(c, radius: 0.22, stroke: st(ink))
    circle(c, radius: 0.05, fill: ink, stroke: none)
    content((c.at(0) + 0.5, c.at(1) - 0.5), $bold(B)$)
    content((c.at(0), c.at(1) - 4.0), $bold(v) times bold(B)$)
  }
  if k >= 3 {
    content((1.0, 4.4), boxed(fm($(partial f)/(partial t) + bold(v) dot nabla_bold(r) f + q/m (bold(E) + bold(v) times bold(B)) dot nabla_bold(v) f = C[f]$, [Boltzmann equation, convective form]), c: verm), anchor: "west")
    content((18.3, 4.4), $(D f)/(D t) = C[f]$, anchor: "west")
    content((23.2, 4.4), fm($C[f] = 0$, [Vlasov equation]), anchor: "west")
  }
  if k >= 4 {
    content((1.0, 0.9), fm($nabla_bold(z) dot dot(bold(z)) = 0 quad => quad dif^3 r thin dif^3 v = "const along orbits"$, [Liouville theorem]), anchor: "west")
  }
})


// ---------------------------------------------------------------- summary
#let board-summary = {
  set text(size: 20pt)
  show math.equation.where(block: false): it => box(math.equation(block: true, it.body))
  show math.equation: set text(size: 23pt)
  let cell(tag, ..lines) = box(width: 100%, height: 100%, inset: 12pt, stroke: 0.6pt + faint, radius: 3pt,
    stack(dir: ttb, spacing: 1fr, text(size: 14pt, fill: muted, tag), ..lines.pos(), []))
  grid(columns: (1fr, 1fr, 1fr), rows: (1fr, 1fr), gutter: 12pt,
    cell[(a)][$N_upright(D) = n lambda_upright(D)^3 >> 1$][$nu_"gas" = n pi d^2 v$][$nu_(e i) prop n_e ln Lambda slash T_e^(3 slash 2)$][$sum_i Delta theta_i^2 tilde 1$],
    cell[(b)][$lambda_"mfp" = 1 slash (n sigma)$][$nu = v slash lambda_"mfp"$][$S = e^(-ell slash lambda_"mfp")$][$lambda_"mfp" prop T^2 slash (n ln Lambda)$],
    cell[(c)][$dif N = f(bold(r), bold(v), t) thin dif^3 r thin dif^3 v$][$n = integral f thin dif^3 v$][$f_upright(M) prop n e^(-m |bold(v) - bold(u)|^2 slash 2 k_upright(B) T)$],
    cell[(d)][$N = f thin dif x thin dif v$][$partial_t N = 1 + 2 + 3 + 4 + upright(C)$][$f_0 (x - v t, v)$][$C[f] -> f_upright(M)$],
    cell[(e)][$(D g)/(D t) = (partial g)/(partial t) + bold(u) dot nabla g$][$D/(D t) = partial_t + bold(v) dot nabla_bold(r) + bold(a) dot nabla_bold(v)$],
    cell[(f)][$partial_t f + nabla_bold(z) dot (dot(bold(z)) f) = C[f]$][$nabla_bold(z) dot dot(bold(z)) = 0$][$partial_t f + dot(bold(z)) dot nabla_bold(z) f = C[f]$],
  )
}
