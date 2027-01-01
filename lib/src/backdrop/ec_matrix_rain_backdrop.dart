// ec_matrix_rain_backdrop.dart

import 'dart:math' as math;

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultMatrixColor = Color.rgba(
  (EcSimMatrixRainDefaults.color >> 16) & 0xFF,
  (EcSimMatrixRainDefaults.color >> 8) & 0xFF,
  EcSimMatrixRainDefaults.color & 0xFF,
  ((EcSimMatrixRainDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Cyberpunk glowing digital rain-streaks backdrop rendered on `<canvas>`.
class const EcMatrixRainBackdrop({
  super.key,

  /// Primary neon streak color.
  final Color color = _kDefaultMatrixColor,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `0.65`.
  @override final double opacity = EcSimMatrixRainDefaults.opacity,

  /// Number of falling digital rain columns. Must be positive. Defaults to `28`.
  final int columnCount = EcSimMatrixRainDefaults.columnCount,

  /// Fall speed multiplier. Set to `0.0` for frozen streaks. Defaults to `1.0`.
  final double speed = EcSimMatrixRainDefaults.speed,

  /// Trail width in CSS pixels. Must be positive. Defaults to `2.0`.
  final double strokeWidth = EcSimMatrixRainDefaults.strokeWidth,

  /// Deterministic random seed. Defaults to `7`.
  final int seed = EcSimMatrixRainDefaults.seed,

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
    : assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      ),
      assert(columnCount > 0, 'columnCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.');

  @override
  State<EcMatrixRainBackdrop> createState() => _EcMatrixRainBackdropState();
}

class _EcMatrixRainBackdropState extends State<EcMatrixRainBackdrop>
    with EcBackdropCanvasMixin<EcMatrixRainBackdrop> {
  late EcSimMatrixRain _sim;
  late EcRgba _rgbaColor;
  late List<String> _headBucketColors;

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

  void _rebuildColors() {
    _rgbaColor = ecParseColor(component.color);
    final headBase = _rgbaColor.lerp(EcRgba.white, 0.55);
    _headBucketColors = List<String>.generate(EcSimMatrixRain.headBucketCount, (
      bucket,
    ) {
      final repBright =
          0.45 + ((bucket + 0.5) / EcSimMatrixRain.headBucketCount) * 0.55;
      return headBase.toCss(repBright);
    }, growable: false);
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimMatrixRain(count: component.columnCount, seed: component.seed);
    _rebuildColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcMatrixRainBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.columnCount != component.columnCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(count: component.columnCount, seed: component.seed);
    }
    if (oldComponent.color != component.color) {
      _rebuildColors();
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
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset();
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    _sim.computeFrame(
      width: width,
      height: height,
      strokeWidth: component.strokeWidth,
    );

    final n = _sim.count;
    final colX = _sim.colX;
    final colTailY = _sim.colTailY;
    final colHeadY = _sim.colHeadY;
    final brightness = _sim.brightness;
    final sw = component.strokeWidth;
    final halfW = sw * 0.5;

    for (var i = 0; i < n; i++) {
      final x = colX[i];
      final tailY = colTailY[i];
      final headY = colHeadY[i];
      if (headY <= tailY) continue;
      final bright = brightness[i];
      final grad = context.createLinearGradient(0.0, tailY, 0.0, headY);
      grad.addColorStop(0.0, _rgbaColor.toCss(0.0));
      grad.addColorStop(0.72, _rgbaColor.toCss(bright * 0.45));
      grad.addColorStop(1.0, _rgbaColor.toCss(bright));
      context.fillStyle = grad;
      context.fillRect(x - halfW, tailY, sw, headY - tailY);
    }

    final headRadius = sw * 0.85;
    final buckets = _sim.headBucketPoints;
    for (var b = 0; b < EcSimMatrixRain.headBucketCount; b++) {
      final buf = buckets[b];
      if (buf.isEmpty) continue;
      context.fillStyle = _headBucketColors[b].toJS;
      context.beginPath();
      for (var i = 0; i < buf.length; i += 2) {
        final hx = buf[i];
        final hy = buf[i + 1];
        context.moveTo(hx + headRadius, hy);
        context.arc(hx, hy, headRadius, 0.0, math.pi * 2.0);
      }
      context.fill();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
