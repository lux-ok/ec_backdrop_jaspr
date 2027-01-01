// ec_ripple_backdrop.dart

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

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcSimAlignment;

const Color _kDefaultRippleColor = Color.rgba(
  (EcSimRippleDefaults.color >> 16) & 0xFF,
  (EcSimRippleDefaults.color >> 8) & 0xFF,
  EcSimRippleDefaults.color & 0xFF,
  ((EcSimRippleDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Expanding concentric sonar / water-ripple backdrop rendered on `<canvas>`.
class const EcRippleBackdrop({
  super.key,

  /// Base color of expanding ripple rings.
  final Color color = _kDefaultRippleColor,

  /// Origin point from which concentric rings expand.
  /// Defaults to [EcSimAlignment.center].
  final EcSimAlignment center = EcSimAlignment.center,

  /// Number of simultaneous concentric rings. Must be positive.
  /// Defaults to `4`.
  final int ringCount = EcSimRippleDefaults.ringCount,

  /// Ring outline stroke width in CSS pixels. Defaults to `1.5`.
  final double strokeWidth = EcSimRippleDefaults.strokeWidth,

  /// Cycle expansion speed in full cycles per second. Defaults to `0.35`.
  final double speed = EcSimRippleDefaults.speed,

  /// Whether to draw a soft translucent fill inside each expanding ring.
  /// Defaults to `false`.
  final bool fill = EcSimRippleDefaults.fill,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimRippleDefaults.opacity,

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
    : assert(ringCount > 0, 'ringCount must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRippleBackdrop> createState() => _EcRippleBackdropState();
}

class _EcRippleBackdropState extends State<EcRippleBackdrop>
    with EcBackdropCanvasMixin<EcRippleBackdrop> {
  final EcSimRipple _sim = EcSimRipple();
  late EcRgba _rgbaColor;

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
    _rgbaColor = ecParseColor(component.color);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcRippleBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.color != component.color) {
      _rgbaColor = ecParseColor(component.color);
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
    if (_rgbaColor.a <= 0.0) return;

    _sim.computeFrame(
      width: width,
      height: height,
      center: component.center,
      ringCount: component.ringCount,
    );

    final ox = _sim.originX;
    final oy = _sim.originY;
    final n = _sim.ringCount;
    final radii = _sim.ringRadii;
    final alphaFactors = _sim.ringAlphaFactors;
    final doFill = component.fill;
    context.lineWidth = component.strokeWidth;

    for (var i = 0; i < n; i++) {
      final radius = radii[i];
      final factor = alphaFactors[i];
      if (radius <= 0.0 || factor <= 0.0) continue;

      context.beginPath();
      context.arc(ox, oy, radius, 0.0, math.pi * 2.0);
      if (doFill) {
        context.fillStyle = _rgbaColor.toCss(factor * 0.22).toJS;
        context.fill();
      }
      context.strokeStyle = _rgbaColor.toCss(factor).toJS;
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
