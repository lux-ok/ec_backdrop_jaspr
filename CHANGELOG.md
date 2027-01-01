## 0.1.1

* Completed full 28-backdrop parity with `ec_backdrop_flutter` on top of `ec_sim_dart`:
  * Added 24 animated Canvas2D backdrops (`aurora`, `bokeh`, `caustics`, `dnaHelix`, `fireflies`, `flowField`, `gameOfLife`, `halftone`, `lightning`, `lissajous`, `lowPoly`, `matrixRain`, `metaballs`, `petals`, `plexus`, `radar`, `rain`, `ripple`, `snow`, `starfield`, `topographic`, `tvNoise`, `warp`, `wave`) alongside `birds`.
  * Added 3 SSR-safe static CSS/SVG backdrops (`blur`, `grid`, `vignette`).
* Added CSS-idiomatic host components: `EcBackdropBox` (with `.expand`, `.viewport`, semantic `tag`, multi-backdrop `backdrops`, and `EcBackdropSizeBehavior`) and `EcBackdropLayer` (`position: fixed`).
* Added pure-Dart CSS color parsing and `EcRgba` utilities plus `globalAlpha` hygiene in `EcBackdropCanvasMixin`.
* Added a standalone 28-backdrop interactive Jaspr Web gallery in `demo/` (`jaspr_cli` client mode) and GitHub Pages deployment workflow.
* Expanded unit and `jaspr_test` component test coverage across all 28 backdrops, containers, and color utilities.

## 0.0.1

* Initial preview release of `ec_backdrop_jaspr` powered by `ec_sim_dart` (`^0.1.0`).
* Added SSR-safe `<canvas>` runtime (`EcBackdropCanvasMixin`) using `package:universal_web`, `GlobalNodeKey<web.HTMLCanvasElement>`, `ResizeObserver`, DPR scaling, `requestAnimationFrame`, and CSS opacity fade transitions.
* Added `EcBackdrop` / `EcAnimatedBackdrop` interfaces, `EcBackdropStatus`, and `EcBackdropController` backed by `ec_sim_dart`'s `EcSimMotionState`.
* Added `EcBirdsBackdrop` (`EcBackdrop.birds`) with all four built-in shapes (`silhouette`, `swift`, `origami`, `dart`), color-batched Canvas2D rendering, and custom `EcBirdPainter` hook.
* Added unit and `jaspr_test` component tests plus a minimal Jaspr example.
