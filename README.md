# ec_backdrop_jaspr

High-performance, zero-allocation procedural animated backdrops for [Jaspr](https://jaspr.site), powered by [`ec_sim_dart`](https://pub.dev/packages/ec_sim_dart).

> **Early preview (`v0.0.1`)**: Ships the shared SSR-safe `<canvas>` runtime, `EcBackdropController`, and the first backdrop (`EcBackdrop.birds`) to validate cross-platform parity with [`ec_backdrop_flutter`](https://pub.dev/packages/ec_backdrop_flutter). The remaining 27 backdrops will follow incrementally toward `1.0.0`.

## Highlights

- **SSR & static generation safe**: Uses `package:universal_web` and gates all DOM / `CanvasRenderingContext2D` / `ResizeObserver` / `requestAnimationFrame` work behind `kIsWeb`.
- **Shared pure-Dart physics**: Reuses `EcSimBirds`, `EcSimMotionState`, `EcSimArgb`, and canonical defaults directly from `ec_sim_dart` (`^0.1.0`).
- **Low-overhead Canvas2D rendering**: Batches built-in bird silhouettes by color bucket per frame with DPR-aware backing buffer sizing.
- **Zero idle CPU cost**: Cancels `requestAnimationFrame` when paused, stopped, `opacity == 0.0`, or both `speed` and `flapSpeed` are `0.0`.
- **Pointer passthrough by default**: Renders with `pointer-events: none` so clicks and gestures pass through cleanly to underlying content.
- **Unified playback control**: Supports `EcBackdropController` (`start`, `pause`, `stop`, `restart`, `toggle`), `autoStart`, and CSS opacity `fadeInDuration` / `fadeOutDuration`.

## Installation

```bash
dart pub add ec_backdrop_jaspr
```

Or add it to your `pubspec.yaml`:

```yaml
dependencies:
  ec_backdrop_jaspr: ^0.0.1
```

## Quick Usage

Place `EcBackdrop.birds` inside a positioned container (such as `position: relative`):

```dart
import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class HeroSection extends StatefulComponent {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  late final EcBackdropController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EcBackdropController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return div(
      styles: Styles(
        position: Position.relative(),
        width: 100.percent,
        height: 400.px,
        overflow: Overflow.hidden,
      ),
      [
        EcBackdrop.birds(
          controller: _controller,
          birdCount: 48,
          shape: EcBirdShape.swift,
          boundary: EcBirdsBoundary.softTurn,
        ),
        div([Component.text('Hello Jaspr')]),
      ],
    );
  }
}
```

## Available Backdrops

- **v0.0.1**: `EcBirdsBackdrop` (`EcBackdrop.birds`)
- **Planned**: Full parity with all 28 effects from `ec_backdrop_flutter`.

## Running the Example Locally

Compile `example/main.dart` with `dart compile js` (no `jaspr_cli` required) and serve the generated bundle:

```bash
mkdir -p example/build/web
cp example/web/index.html example/build/web/index.html
dart compile js example/main.dart -o example/build/web/main.dart.js
python3 -m http.server 8080 --directory example/build/web
```

Then open `http://localhost:8080` to test `EcBirdsBackdrop`, playback controls, shape/boundary switching, and background click passthrough.

## Local Verification

```bash
dart pub get
dart format --output=none --set-exit-if-changed lib/ test/ example/
dart analyze
dart test
dart doc
```

## License

MIT License — see [LICENSE](LICENSE) for details.
