// ec_rain_backdrop.dart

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

const Color _kDefaultRainColor = Color.rgba(
  (EcSimRainDefaults.color >> 16) & 0xFF,
  (EcSimRainDefaults.color >> 8) & 0xFF,
  EcSimRainDefaults.color & 0xFF,
  ((EcSimRainDefaults.color >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultSplashColor = Color.rgba(
  (EcSimRainDefaults.splashColor >> 16) & 0xFF,
  (EcSimRainDefaults.splashColor >> 8) & 0xFF,
  EcSimRainDefaults.splashColor & 0xFF,
  ((EcSimRainDefaults.splashColor >> 24) & 0xFF) / 255.0,
);

/// Slanted parallax rainfall backdrop with ground-impact splash ripples.
class const EcRainBackdrop({
  super.key,

  /// Number of falling raindrop streaks. Must be positive. Defaults to `95`.
  final int dropCount = EcSimRainDefaults.dropCount,

  /// Base color of falling rain streaks.
  final Color color = _kDefaultRainColor,

  /// Color of elliptical ground-impact splash ripples.
  final Color splashColor = _kDefaultSplashColor,

  /// Rainfall speed multiplier. Set to `0.0` for frozen rain.
  final double speed = EcSimRainDefaults.speed,

  /// Wind slant angle in radians. Defaults to `0.18`.
  final double angle = EcSimRainDefaults.angle,

  /// Base stroke width of foreground rain streaks in CSS pixels.
  final double strokeWidth = EcSimRainDefaults.strokeWidth,

  /// Whether to render expanding elliptical splash rings near the bottom edge.
  final bool showSplashes = EcSimRainDefaults.showSplashes,

  /// Deterministic random seed. Defaults to `109`.
  final int seed = EcSimRainDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimRainDefaults.opacity,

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
    : assert(dropCount > 0, 'dropCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRainBackdrop> createState() => _EcRainBackdropState();
}

class _EcRainBackdropState extends State<EcRainBackdrop>
    with EcBackdropCanvasMixin<EcRainBackdrop> {
  late final EcSimRain _sim;
  late EcRgba _rgbaColor;
  late EcRgba _rgbaSplash;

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
    _sim = EcSimRain(count: component.dropCount, seed: component.seed);
    _rgbaColor = ecParseColor(component.color);
    _rgbaSplash = ecParseColor(component.splashColor);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcRainBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.dropCount != component.dropCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(count: component.dropCount, seed: component.seed);
    }
    if (oldComponent.color != component.color) {
      _rgbaColor = ecParseColor(component.color);
    }
    if (oldComponent.splashColor != component.splashColor) {
      _rgbaSplash = ecParseColor(component.splashColor);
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
    _sim.step(
      dt,
      speed: component.speed,
      angle: component.angle,
      showSplashes: component.showSplashes,
    );
  }

  @override
  void onBackdropReset() {
    _sim.reset(count: component.dropCount, seed: component.seed);
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    _sim.computeFrame(width: width, height: height, angle: component.angle);

    final dx = _sim.streakDx;
    final dy = _sim.streakDy;
    final n = _sim.count;
    final x = _sim.x;
    final y = _sim.y;
    final depth = _sim.depth;
    final length = _sim.length;
    final sw = component.strokeWidth;

    context.lineCap = 'round';

    // Far layer
    context.beginPath();
    for (var i = 0; i < n; i++) {
      if (depth[i] > EcSimRain.nearLayerThreshold) continue;
      final px = x[i];
      final py = y[i];
      final len = length[i];
      context
        ..moveTo(px, py)
        ..lineTo(px - dx * len, py - dy * len);
    }
    context.strokeStyle = _rgbaColor.toCss(0.5).toJS;
    context.lineWidth = sw * 0.7;
    context.stroke();

    // Near layer
    context.beginPath();
    for (var i = 0; i < n; i++) {
      if (depth[i] <= EcSimRain.nearLayerThreshold) continue;
      final px = x[i];
      final py = y[i];
      final len = length[i];
      context
        ..moveTo(px, py)
        ..lineTo(px - dx * len, py - dy * len);
    }
    context.strokeStyle = _rgbaColor.toCss().toJS;
    context.lineWidth = sw;
    context.stroke();

    if (component.showSplashes) {
      context.lineWidth = sw * 0.85;
      for (var s = 0; s < EcSimRain.splashPoolSize; s++) {
        final age = _sim.splashAge[s];
        if (age >= 1.0) continue;
        final rx = EcSimRain.splashRadiusX(age);
        final ry = EcSimRain.splashRadiusY(age);
        final factor = EcSimRain.splashAlphaFactor(age);
        context.strokeStyle = _rgbaSplash.toCss(factor).toJS;
        context.beginPath();
        context.ellipse(
          _sim.splashX[s],
          _sim.splashY[s],
          rx,
          ry,
          0.0,
          0.0,
          math.pi * 2.0,
        );
        context.stroke();
      }
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
