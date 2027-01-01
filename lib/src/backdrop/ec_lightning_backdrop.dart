// ec_lightning_backdrop.dart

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

const Color _kDefaultLightningColor = Color.rgba(
  (EcSimLightningDefaults.color >> 16) & 0xFF,
  (EcSimLightningDefaults.color >> 8) & 0xFF,
  EcSimLightningDefaults.color & 0xFF,
  ((EcSimLightningDefaults.color >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultLightningCore = Color.rgba(
  (EcSimLightningDefaults.coreColor >> 16) & 0xFF,
  (EcSimLightningDefaults.coreColor >> 8) & 0xFF,
  EcSimLightningDefaults.coreColor & 0xFF,
  ((EcSimLightningDefaults.coreColor >> 24) & 0xFF) / 255.0,
);

/// Fractal lightning / plasma-arc backdrop generated via midpoint displacement.
class const EcLightningBackdrop({
  super.key,

  /// Outer plasma glow color.
  final Color color = _kDefaultLightningColor,

  /// Inner bright electric core color.
  final Color coreColor = _kDefaultLightningCore,

  /// Maximum number of concurrent bolt slots. Defaults to `2`.
  final int boltCount = EcSimLightningDefaults.boltCount,

  /// Average strikes per second per bolt slot. Defaults to `0.65`.
  final double frequency = EcSimLightningDefaults.frequency,

  /// Core stroke width in CSS pixels. Defaults to `2.0`.
  final double strokeWidth = EcSimLightningDefaults.strokeWidth,

  /// Simulation speed multiplier. Set to `0.0` to freeze.
  final double speed = EcSimLightningDefaults.speed,

  /// Deterministic random seed. Defaults to `113`.
  final int seed = EcSimLightningDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimLightningDefaults.opacity,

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
    : assert(boltCount > 0, 'boltCount must be positive.'),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLightningBackdrop> createState() => _EcLightningBackdropState();
}

class _EcLightningBackdropState extends State<EcLightningBackdrop>
    with EcBackdropCanvasMixin<EcLightningBackdrop> {
  late final EcSimLightning _sim;
  late EcRgba _rgbaColor;
  late EcRgba _rgbaCore;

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
    _sim = EcSimLightning(boltCount: component.boltCount, seed: component.seed);
    _rgbaColor = ecParseColor(component.color);
    _rgbaCore = ecParseColor(component.coreColor);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcLightningBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.boltCount != component.boltCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(boltCount: component.boltCount, seed: component.seed);
    }
    if (oldComponent.color != component.color) {
      _rgbaColor = ecParseColor(component.color);
    }
    if (oldComponent.coreColor != component.coreColor) {
      _rgbaCore = ecParseColor(component.coreColor);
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
  void onBackdropResize(double width, double height) {
    _sim.ensureSize(width, height);
  }

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed, frequency: component.frequency);
  }

  @override
  void onBackdropReset() {
    _sim.reset(boltCount: component.boltCount, seed: component.seed);
  }

  static void _appendPolyline(
    web.CanvasRenderingContext2D ctx,
    Float64List xs,
    Float64List ys,
  ) {
    ctx.moveTo(xs[0], ys[0]);
    for (var i = 1; i < xs.length; i++) {
      ctx.lineTo(xs[i], ys[i]);
    }
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    _sim.ensureSize(width, height);
    context.lineCap = 'round';
    context.lineJoin = 'round';
    final sw = component.strokeWidth;

    for (final bolt in _sim.bolts) {
      final flicker = EcSimLightning.flickerFactor(bolt.life);
      if (flicker <= 0.0) continue;

      // Main bolt wide outer halo.
      context.beginPath();
      _appendPolyline(context, bolt.mx, bolt.my);
      context.strokeStyle = _rgbaColor.toCss(flicker * 0.22).toJS;
      context.lineWidth = sw * 5.2;
      context.stroke();

      // Main bolt mid plasma glow.
      context.strokeStyle = _rgbaColor.toCss(flicker * 0.52).toJS;
      context.lineWidth = sw * 2.4;
      context.stroke();

      // Branches mid plasma glow.
      context.beginPath();
      _appendPolyline(context, bolt.b1x, bolt.b1y);
      _appendPolyline(context, bolt.b2x, bolt.b2y);
      context.lineWidth = sw * 1.4;
      context.stroke();

      // Main bolt core.
      context.beginPath();
      _appendPolyline(context, bolt.mx, bolt.my);
      context.strokeStyle = _rgbaCore.toCss(flicker).toJS;
      context.lineWidth = sw;
      context.stroke();

      // Branches core.
      context.beginPath();
      _appendPolyline(context, bolt.b1x, bolt.b1y);
      _appendPolyline(context, bolt.b2x, bolt.b2y);
      context.strokeStyle = _rgbaCore.toCss(flicker * 0.75).toJS;
      context.lineWidth = sw * 0.55;
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
