// ec_fireflies_backdrop.dart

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

const Color _kDefaultFirefly0 = Color.rgba(
  (EcSimFirefliesDefaults.color0 >> 16) & 0xFF,
  (EcSimFirefliesDefaults.color0 >> 8) & 0xFF,
  EcSimFirefliesDefaults.color0 & 0xFF,
  ((EcSimFirefliesDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultFirefly1 = Color.rgba(
  (EcSimFirefliesDefaults.color1 >> 16) & 0xFF,
  (EcSimFirefliesDefaults.color1 >> 8) & 0xFF,
  EcSimFirefliesDefaults.color1 & 0xFF,
  ((EcSimFirefliesDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultFirefly2 = Color.rgba(
  (EcSimFirefliesDefaults.color2 >> 16) & 0xFF,
  (EcSimFirefliesDefaults.color2 >> 8) & 0xFF,
  EcSimFirefliesDefaults.color2 & 0xFF,
  ((EcSimFirefliesDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Bioluminescent fireflies backdrop with smooth Brownian drift and breathing
/// multi-ring halos.
class const EcFirefliesBackdrop({
  super.key,

  /// Number of fireflies. Must be positive. Defaults to `36`.
  final int count = EcSimFirefliesDefaults.count,

  /// Color palette assigned across fireflies.
  final List<Color> colors = const [
    _kDefaultFirefly0,
    _kDefaultFirefly1,
    _kDefaultFirefly2,
  ],

  /// Maximum core radius of each firefly in CSS pixels. Defaults to `3.2`.
  final double maxRadius = EcSimFirefliesDefaults.maxRadius,

  /// Outer soft halo radius multiplier relative to core radius.
  /// Defaults to `4.2`.
  final double glowScale = EcSimFirefliesDefaults.glowScale,

  /// Drift speed multiplier. Set to `0.0` for stationary pulsing fireflies.
  final double speed = EcSimFirefliesDefaults.speed,

  /// Breathing luminescence frequency multiplier. Defaults to `1.6`.
  final double pulseSpeed = EcSimFirefliesDefaults.pulseSpeed,

  /// Deterministic random seed. Defaults to `29`.
  final int seed = EcSimFirefliesDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimFirefliesDefaults.opacity,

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
    : assert(count > 0, 'count must be positive.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(glowScale >= 1.0, 'glowScale must be at least 1.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(pulseSpeed >= 0.0, 'pulseSpeed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFirefliesBackdrop> createState() => _EcFirefliesBackdropState();
}

class _EcFirefliesBackdropState extends State<EcFirefliesBackdrop>
    with EcBackdropCanvasMixin<EcFirefliesBackdrop> {
  late final EcSimFireflies _sim;
  List<EcRgba> _rgbaColors = const [];

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate =>
      component.speed > 0.0 || component.pulseSpeed > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  @override
  void initState() {
    super.initState();
    _sim = EcSimFireflies(
      count: component.count,
      colorCount: component.colors.length,
      seed: component.seed,
    );
    _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcFirefliesBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.count != component.count ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        count: component.count,
        colorCount: component.colors.length,
        seed: component.seed,
      );
    } else if (oldComponent.colors.length != component.colors.length) {
      _sim.reassignColors(component.colors.length, component.seed);
    }
    if (oldComponent.colors != component.colors) {
      _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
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
    _sim.step(dt, speed: component.speed, pulseSpeed: component.pulseSpeed);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: component.count,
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
    if (_rgbaColors.isEmpty) return;
    _sim.computeFrame(
      width: width,
      height: height,
      maxRadius: component.maxRadius,
      glowScale: component.glowScale,
    );

    final n = _sim.count;
    final x = _sim.x;
    final y = _sim.y;
    final renderRadius = _sim.renderRadius;
    final renderMidRadius = _sim.renderMidRadius;
    final renderHaloRadius = _sim.renderHaloRadius;
    final renderAlphaFactor = _sim.renderAlphaFactor;
    final colorIndex = _sim.colorIndex;
    final cLen = _rgbaColors.length;

    for (var i = 0; i < n; i++) {
      final base = _rgbaColors[colorIndex[i] % cLen];
      final factor = renderAlphaFactor[i];
      final cx = x[i];
      final cy = y[i];

      context.fillStyle = base.toCss(factor * 0.14).toJS;
      context.beginPath();
      context.arc(cx, cy, renderHaloRadius[i], 0.0, math.pi * 2.0);
      context.fill();

      context.fillStyle = base.toCss(factor * 0.34).toJS;
      context.beginPath();
      context.arc(cx, cy, renderMidRadius[i], 0.0, math.pi * 2.0);
      context.fill();

      context.fillStyle = base.toCss(factor).toJS;
      context.beginPath();
      context.arc(cx, cy, renderRadius[i], 0.0, math.pi * 2.0);
      context.fill();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
