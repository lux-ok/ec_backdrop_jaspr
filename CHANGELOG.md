## 0.0.1

* Initial preview release of `ec_backdrop_jaspr` powered by `ec_sim_dart` (`^0.1.0`).
* Added SSR-safe `<canvas>` runtime (`EcBackdropCanvasMixin`) using `package:universal_web`, `GlobalNodeKey<web.HTMLCanvasElement>`, `ResizeObserver`, DPR scaling, `requestAnimationFrame`, and CSS opacity fade transitions.
* Added `EcBackdrop` / `EcAnimatedBackdrop` interfaces, `EcBackdropStatus`, and `EcBackdropController` backed by `ec_sim_dart`'s `EcSimMotionState`.
* Added `EcBirdsBackdrop` (`EcBackdrop.birds`) with all four built-in shapes (`silhouette`, `swift`, `origami`, `dart`), color-batched Canvas2D rendering, and custom `EcBirdPainter` hook.
* Added unit and `jaspr_test` component tests plus a minimal Jaspr example.
