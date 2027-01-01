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

- [ ] Investigate and fix/verify `shape` (`silhouette` / `swift` / `origami` / `dart`) and `boundary` (`softTurn` / `wrap`) button switching in `example/main.dart` inside a real browser.
- [ ] (Optional) Set up `jaspr_cli` (`jaspr serve`) and an interactive gallery app for live side-by-side comparison against `ec_backdrop_flutter`.

## 2. Host Container Component(s) (`EcBackdropBox` / `EcBackdropContainer`)

**Why needed in Jaspr?** Every backdrop renders as `position: absolute; inset: 0; pointer-events: none;`. Without a host component, every consumer has to repeat `position: relative`, `overflow: hidden`, and stacking-context (`isolation: isolate` / `z-index`) CSS boilerplate.

- [ ] Decide API scope: a single CSS-idiomatic `EcBackdropBox` (accepting `classes`, `styles`, `id`) vs providing both `EcBackdropBox` and `EcBackdropContainer` for 1:1 Flutter naming parity. *(On the web, CSS `Styles` already covers what distinguishes `SizedBox` from `Container` in Flutter, so starting with a single `EcBackdropBox` is usually cleaner.)*
- [ ] Implement SSR-safe layering (`background` → `backdrop` → `child`) with `EcBackdropSizeBehavior` (`.fallback`, `.child`, `.background`) and pointer passthrough so clicks reach `background` when `child` doesn't intercept them.

## 3. Full 28-Backdrop Parity (backed by `ec_sim_dart`)

Requirements for every new backdrop: reuse `ec_sim_dart` simulation engines and `EcSim*Defaults`, stay SSR-safe (`kIsWeb` guard), expose `const factory EcBackdrop.<name>(...)`, use `EcBackdropCanvasMixin` for animated `<canvas>` effects, support `opacity: 0.0` idle shutdown, and include `jaspr_test` component tests.

### Static Backdrops (3)

- [ ] `blur` — CSS `backdrop-filter: blur(...)` via `EcSimBlur` (note: HTML/CSS has no `TileMode`)
- [ ] `grid` — CSS/SVG/Canvas grid via `EcSimGrid`
- [ ] `vignette` — CSS `radial-gradient(...)` via `EcSimVignette`

### Animated Backdrops (25)

- [x] `birds` (`EcBirdsBackdrop`, shipped in `v0.0.1`)
- [ ] `aurora`
- [ ] `bokeh`
- [ ] `caustics`
- [ ] `dnaHelix`
- [ ] `fireflies`
- [ ] `flowField`
- [ ] `gameOfLife`
- [ ] `halftone`
- [ ] `lightning`
- [ ] `lissajous`
- [ ] `lowPoly`
- [ ] `matrixRain`
- [ ] `metaballs`
- [ ] `petals`
- [ ] `plexus`
- [ ] `radar`
- [ ] `rain`
- [ ] `ripple`
- [ ] `snow`
- [ ] `starfield`
- [ ] `topographic`
- [ ] `tvNoise`
- [ ] `warp`
- [ ] `wave`

## 4. Pre-1.0 Cross-Platform Polish

- [ ] Log any `ec_sim_dart` API friction found while porting effects (e.g., `EcSimBirds.reassignColors` positional vs named params, `EcSimArgb` → Jaspr `const Color.rgba(...)` ergonomics) to align before `1.0.0`.
- [ ] Side-by-side verify defaults, motion speed, DPR crispness, resize behavior, `opacity: 0.0` idle teardown, hit-test passthrough, and `EcBackdropController` lifecycle with `ec_backdrop_flutter`.
