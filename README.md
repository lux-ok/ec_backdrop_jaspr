# ec_backdrop_jaspr

High-performance, SSR-safe procedural animated and static backdrops for [Jaspr](https://jaspr.site), powered by [`ec_sim_dart`](https://pub.dev/packages/ec_sim_dart).

Designed as the Jaspr Web counterpart to [`ec_backdrop_flutter`](https://pub.dev/packages/ec_backdrop_flutter), featuring all **28 declarative backdrops** (25 animated Canvas2D + 3 static CSS/SVG), unified `EcBackdropController` playback control, and CSS-idiomatic host components (`EcBackdropBox` and `EcBackdropLayer`).

## Features

- **28 backdrops** via the unified `EcBackdrop.<name>(...)` factory namespace:
  - **Animated (25)**: `aurora`, `birds`, `bokeh`, `caustics`, `dnaHelix`, `fireflies`, `flowField`, `gameOfLife`, `halftone`, `lightning`, `lissajous`, `lowPoly`, `matrixRain`, `metaballs`, `petals`, `plexus`, `radar`, `rain`, `ripple`, `snow`, `starfield`, `topographic`, `tvNoise`, `warp`, `wave`.
  - **Static (3)**: `blur`, `grid`, `vignette`.
- **SSR-safe runtime**: every Canvas2D backdrop guards DOM access with `kIsWeb` and cleanly unmounts when stopped or at `opacity: 0.0`.
- **Zero-allocation simulation**: reuses `ec_sim_dart` typed-data simulation buffers, `ResizeObserver` DPR scaling, and `requestAnimationFrame` teardown when idle.
- **CSS-idiomatic containers**:
  - `EcBackdropBox` (plus `.expand` and `.viewport`): isolates stacking context (`isolation: isolate`), clips overflow, supports `background` / `backdrop` / `backdrops` / `child` / `children` slots, `EcBackdropSizeBehavior` (`.fallback`, `.child`, `.background`), and semantic HTML `tag`.
  - `EcBackdropLayer`: `position: fixed; inset: 0; pointer-events: none` full-viewport background layer.

## Usage

```dart
import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

Component buildHero() => EcBackdropBox.viewport(
  color: const Color.rgb(11, 17, 32),
  backdrop: const EcBackdrop.aurora(),
  backdrops: const [EcBackdrop.grid(pattern: EcGridPattern.dots)],
  padding: Padding.all(24.px),
  child: h1([Component.text('Hello Jaspr')]),
);
```

### Playback Control

```dart
final controller = EcBackdropController();
// ...
controller.pause();
controller.start();
controller.restart();
controller.stop();
// Remember to call controller.dispose() in State.dispose().
```

## Interactive Demo (GitHub Pages)

The standalone gallery in `demo/` lets you browse, search, tune parameters, switch themes/backgrounds, test click passthrough, and copy Dart snippets for all 28 backdrops:

```bash
dart pub get --directory demo
mkdir -p demo/build/web
cp -r demo/web/* demo/build/web/
dart compile js -O2 demo/lib/main.dart -o demo/build/web/main.dart.js
python3 -m http.server 8080 --directory demo/build/web
```

## License

MIT — see [LICENSE](LICENSE).
