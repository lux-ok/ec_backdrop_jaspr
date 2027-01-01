# `ec_backdrop_jaspr` TODO

Goal: Reach full 28-backdrop parity with `ec_backdrop_flutter` on top of `ec_sim_dart`, keeping every component SSR-safe, zero-allocation in hot loops, and idiomatic for HTML/CSS + Canvas2D.

## References

- `ec_backdrop_flutter` (Flutter reference implementation):
  - GitHub: https://github.com/lux-ok/ec_backdrop_flutter
  - pub.dev: https://pub.dev/packages/ec_backdrop_flutter
- `ec_sim_dart` (shared pure-Dart simulation & math core):
  - GitHub: https://github.com/lux-ok/ec_sim_dart
  - pub.dev: https://pub.dev/packages/ec_sim_dart

## 1. Immediate Follow-ups (`v0.0.2`)

- [ ] Verify `shape` (`silhouette` / `swift` / `origami` / `dart`) and `boundary` (`softTurn` / `wrap`) button switching in a real browser (and enlarged `birdSize` in `example/main.dart` / `demo/`).
- [x] Build interactive 28-backdrop web gallery (`demo/`) and GitHub Pages workflow (`.github/workflows/deploy_pages.yml`).

## 2. Host Container Component(s) (`EcBackdropBox` / `EcBackdropLayer`)

- [x] Decide API scope: CSS-idiomatic `EcBackdropBox` (with `tag`, `classes`, `styles`, `id`, `attributes`, `events`, `backdrops`, `.expand`, `.viewport`) + `EcBackdropLayer` (`position: fixed` full-viewport backdrop layer).
- [x] Implement SSR-safe layering (`background` → `backdrop` / `backdrops` → `child` / `children`) with `EcBackdropSizeBehavior` (`.fallback`, `.child`, `.background`) and pointer passthrough.

## 3. Full 28-Backdrop Parity (backed by `ec_sim_dart`)

### Static Backdrops (3)

- [x] `blur` — CSS `backdrop-filter: blur(...)` via `EcSimBlur` (note: HTML/CSS has no `TileMode`)
- [x] `grid` — repeating inline SVG data URI via `EcSimGrid`
- [x] `vignette` — CSS `radial-gradient(...)` via `EcSimVignette`

### Animated Backdrops (25)

- [x] `birds` (`EcBirdsBackdrop`, shipped in `v0.0.1`)
- [x] `aurora`
- [x] `bokeh`
- [x] `caustics`
- [x] `dnaHelix`
- [x] `fireflies`
- [x] `flowField`
- [x] `gameOfLife`
- [x] `halftone`
- [x] `lightning`
- [x] `lissajous`
- [x] `lowPoly`
- [x] `matrixRain`
- [x] `metaballs`
- [x] `petals`
- [x] `plexus`
- [x] `radar`
- [x] `rain`
- [x] `ripple`
- [x] `snow`
- [x] `starfield`
- [x] `topographic`
- [x] `tvNoise`
- [x] `warp`
- [x] `wave`

## 4. Pre-1.0 Cross-Platform Polish

- [ ] Log any `ec_sim_dart` API friction found while porting effects (e.g., `EcSimBirds.reassignColors` positional vs named params, `EcSimArgb` → Jaspr `const Color.rgba(...)` ergonomics) to align before `1.0.0`.
- [ ] Side-by-side verify defaults, motion speed, DPR crispness, resize behavior, `opacity: 0.0` idle teardown, hit-test passthrough, and `EcBackdropController` lifecycle with `ec_backdrop_flutter`.
