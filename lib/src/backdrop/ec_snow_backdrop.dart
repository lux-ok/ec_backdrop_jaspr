// ec_snow_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultSnowColor = Color.rgba(
  (EcSimSnowDefaults.color >> 16) & 0xFF,
  (EcSimSnowDefaults.color >> 8) & 0xFF,
  EcSimSnowDefaults.color & 0xFF,
  ((EcSimSnowDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Gently falling parallax snowflakes backdrop with depth-bucketed halos.
class const EcSnowBackdrop({
  super.key,

  /// Number of snowflakes. Must be positive. Defaults to `80`.
  final int flakeCount = EcSimSnowDefaults.flakeCount,

  /// Base color of snowflakes.
  final Color color = _kDefaultSnowColor,

  /// Falling speed multiplier. Set to `0.0` for frozen snow.
  final double speed = EcSimSnowDefaults.speed,

  /// Horizontal wind drift factor. Defaults to `0.25`.
  final double wind = EcSimSnowDefaults.wind,

  /// Maximum radius of foreground snowflakes in CSS pixels. Defaults to `3.2`.
  final double maxRadius = EcSimSnowDefaults.maxRadius,

  /// Deterministic random seed. Defaults to `13`.
  final int seed = EcSimSnowDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimSnowDefaults.opacity,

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
    : assert(flakeCount > 0, 'flakeCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcSnowBackdrop> createState() => _EcSnowBackdropState();
}

class _EcSnowBackdropState extends State<EcSnowBackdrop>
    with EcBackdropCanvasMixin<EcSnowBackdrop> {
  late final EcSimSnow _sim;
  late Float64List _radii;
  late Uint8List _isForeground;
  late List<String> _coreColors;
  late List<String> _midHaloColors;
  late List<String> _outerHaloColors;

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

  void _rebuildPalette() {
    final base = ecParseColor(component.color);
    _radii = Float64List(EcSimSnow.bucketCount);
    _isForeground = Uint8List(EcSimSnow.bucketCount);
    _coreColors = List<String>.filled(EcSimSnow.bucketCount, '');
    _midHaloColors = List<String>.filled(EcSimSnow.bucketCount, '');
    _outerHaloColors = List<String>.filled(EcSimSnow.bucketCount, '');

    for (var b = 0; b < EcSimSnow.bucketCount; b++) {
      final repDepth = EcSimSnow.bucketDepth(b);
      _radii[b] = EcSimSnow.bucketDiameter(b, component.maxRadius) * 0.5;
      final factor = 0.35 + 0.65 * repDepth;
      _coreColors[b] = base.toCss(factor);
      if (EcSimSnow.isForegroundBucket(b)) {
        _isForeground[b] = 1;
        _midHaloColors[b] = base.toCss(factor * 0.38);
        _outerHaloColors[b] = base.toCss(factor * 0.20);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimSnow(count: component.flakeCount, seed: component.seed);
    _rebuildPalette();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcSnowBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.flakeCount != component.flakeCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(count: component.flakeCount, seed: component.seed);
    }
    if (oldComponent.color != component.color ||
        oldComponent.maxRadius != component.maxRadius) {
      _rebuildPalette();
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

  static void _fillCircles(
    web.CanvasRenderingContext2D ctx,
    Float32List buf,
    double radius,
    String cssColor,
  ) {
    ctx.fillStyle = cssColor.toJS;
    ctx.beginPath();
    for (var i = 0; i < buf.length; i += 2) {
      final cx = buf[i];
      final cy = buf[i + 1];
      ctx.moveTo(cx + radius, cy);
      ctx.arc(cx, cy, radius, 0.0, math.pi * 2.0);
    }
    ctx.fill();
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    _sim.computeFrame(width: width, height: height, wind: component.wind);

    final bucketPoints = _sim.bucketPoints;
    for (var b = 0; b < EcSimSnow.bucketCount; b++) {
      final buf = bucketPoints[b];
      if (buf.isEmpty) continue;
      final r = _radii[b];
      if (_isForeground[b] != 0) {
        _fillCircles(context, buf, r * 1.9, _outerHaloColors[b]);
        _fillCircles(context, buf, r * 1.4, _midHaloColors[b]);
      }
      _fillCircles(context, buf, r, _coreColors[b]);
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
