// ec_petals_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcPetalShape;

const Color _kDefaultPetal0 = Color.rgba(
  (EcSimPetalsDefaults.color0 >> 16) & 0xFF,
  (EcSimPetalsDefaults.color0 >> 8) & 0xFF,
  EcSimPetalsDefaults.color0 & 0xFF,
  ((EcSimPetalsDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultPetal1 = Color.rgba(
  (EcSimPetalsDefaults.color1 >> 16) & 0xFF,
  (EcSimPetalsDefaults.color1 >> 8) & 0xFF,
  EcSimPetalsDefaults.color1 & 0xFF,
  ((EcSimPetalsDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultPetal2 = Color.rgba(
  (EcSimPetalsDefaults.color2 >> 16) & 0xFF,
  (EcSimPetalsDefaults.color2 >> 8) & 0xFF,
  EcSimPetalsDefaults.color2 & 0xFF,
  ((EcSimPetalsDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// 3D tumbling falling petals / leaves backdrop with wind gusts.
class const EcPetalsBackdrop({
  super.key,

  /// Number of falling petals. Must be positive. Defaults to `42`.
  final int petalCount = EcSimPetalsDefaults.petalCount,

  /// Color palette assigned across petals.
  final List<Color> colors = const [
    _kDefaultPetal0,
    _kDefaultPetal1,
    _kDefaultPetal2,
  ],

  /// Petal silhouette shape. Defaults to [EcPetalShape.sakura].
  final EcPetalShape shape = EcSimPetalsDefaults.shape,

  /// Base petal length in CSS pixels. Defaults to `9.0`.
  final double petalSize = EcSimPetalsDefaults.petalSize,

  /// Fall and tumble speed multiplier. Set to `0.0` for static petals.
  final double speed = EcSimPetalsDefaults.speed,

  /// Horizontal wind strength. Defaults to `0.45`.
  final double wind = EcSimPetalsDefaults.wind,

  /// Deterministic random seed. Defaults to `37`.
  final int seed = EcSimPetalsDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimPetalsDefaults.opacity,

  /// Optional imperative playback controller.
  @override final EcBackdropController? controller,

  /// Whether animation starts automatically on mount. Defaults to `true`.
  @override final bool autoStart = true,

  /// Opacity fade-in duration. Defaults to `300 ms`.
  @override final Duration fadeInDuration = const Duration(milliseconds: 300),

  /// Opacity fade-out duration. Defaults to `300 ms`.
  @override final Duration fadeOutDuration = const Duration(milliseconds: 300),
}) extends StatefulComponent implements EcAnimatedBackdrop {
  this
    : assert(petalCount > 0, 'petalCount must be positive.'),
      assert(petalSize > 0.0, 'petalSize must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcPetalsBackdrop> createState() => _EcPetalsBackdropState();
}

class _EcPetalsBackdropState extends State<EcPetalsBackdrop>
    with EcBackdropCanvasMixin<EcPetalsBackdrop> {
  late final EcSimPetals _sim;
  List<String> _cssColors = const [];

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate => component.speed > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  @override
  void initState() {
    super.initState();
    _sim = EcSimPetals(
      count: component.petalCount,
      colorCount: component.colors.length,
      seed: component.seed,
    );
    _cssColors = [for (final c in component.colors) ecCssColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcPetalsBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.petalCount != component.petalCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        count: component.petalCount,
        colorCount: component.colors.length,
        seed: component.seed,
      );
    } else if (oldComponent.colors.length != component.colors.length) {
      _sim.reassignColors(component.colors.length, component.seed);
    }
    if (oldComponent.colors != component.colors) {
      _cssColors = [for (final c in component.colors) ecCssColor(c)];
    }
    updateBackdropPlayback(
      oldController: oldComponent.controller,
      oldOpacity: oldComponent.opacity,
    );
  }

  @override
  void dispose() {
    disposeBackdropPlayback();
    super.dispose();
  }

  @override
  void onBackdropResize(double width, double height) {}

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed, wind: component.wind);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: component.petalCount,
      colorCount: component.colors.length,
      seed: component.seed,
    );
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    if (_cssColors.isEmpty) return;
    _sim.computeFrame(
      width: width,
      height: height,
      petalSize: component.petalSize,
    );

    final n = _sim.count;
    final x = _sim.x;
    final y = _sim.y;
    final renderSize = _sim.renderSize;
    final basisFx = _sim.basisFx;
    final basisFy = _sim.basisFy;
    final basisRx = _sim.basisRx;
    final basisRy = _sim.basisRy;
    final colorIndex = _sim.colorIndex;
    final cLen = _cssColors.length;

    for (var c = 0; c < cLen; c++) {
      context.beginPath();
      var hasAny = false;
      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % cLen != c) continue;
        hasAny = true;
        final px = x[i];
        final py = y[i];
        final s = renderSize[i];
        final fx = basisFx[i];
        final fy = basisFy[i];
        final rx = basisRx[i];
        final ry = basisRy[i];
        switch (component.shape) {
          case EcPetalShape.sakura:
            _addSakura(context, px, py, fx, fy, rx, ry, s);
          case EcPetalShape.leaf:
            _addLeaf(context, px, py, fx, fy, rx, ry, s);
          case EcPetalShape.diamond:
            _addDiamond(context, px, py, fx, fy, rx, ry, s);
        }
      }
      if (hasAny) {
        context.fillStyle = _cssColors[c].toJS;
        context.fill();
      }
    }
  }

  static void _addSakura(
    web.CanvasRenderingContext2D ctx,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    final baseX = px - fx * (0.65 * s);
    final baseY = py - fy * (0.65 * s);
    ctx
      ..moveTo(baseX, baseY)
      ..quadraticCurveTo(
        px + fx * (0.15 * s) + rx * (0.68 * s),
        py + fy * (0.15 * s) + ry * (0.68 * s),
        px + fx * (0.72 * s) + rx * (0.22 * s),
        py + fy * (0.72 * s) + ry * (0.22 * s),
      )
      ..lineTo(px + fx * (0.48 * s), py + fy * (0.48 * s))
      ..lineTo(
        px + fx * (0.72 * s) - rx * (0.22 * s),
        py + fy * (0.72 * s) - ry * (0.22 * s),
      )
      ..quadraticCurveTo(
        px + fx * (0.15 * s) - rx * (0.68 * s),
        py + fy * (0.15 * s) - ry * (0.68 * s),
        baseX,
        baseY,
      )
      ..closePath();
  }

  static void _addLeaf(
    web.CanvasRenderingContext2D ctx,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    final stemX = px - fx * (0.8 * s);
    final stemY = py - fy * (0.8 * s);
    ctx
      ..moveTo(stemX, stemY)
      ..quadraticCurveTo(
        px + fx * (0.05 * s) + rx * (0.58 * s),
        py + fy * (0.05 * s) + ry * (0.58 * s),
        px + fx * (0.85 * s),
        py + fy * (0.85 * s),
      )
      ..quadraticCurveTo(
        px + fx * (0.05 * s) - rx * (0.58 * s),
        py + fy * (0.05 * s) - ry * (0.58 * s),
        stemX,
        stemY,
      )
      ..closePath();
  }

  static void _addDiamond(
    web.CanvasRenderingContext2D ctx,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    ctx
      ..moveTo(px + fx * (0.78 * s), py + fy * (0.78 * s))
      ..lineTo(px + rx * (0.48 * s), py + ry * (0.48 * s))
      ..lineTo(px - fx * (0.78 * s), py - fy * (0.78 * s))
      ..lineTo(px - rx * (0.48 * s), py - ry * (0.48 * s))
      ..closePath();
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
