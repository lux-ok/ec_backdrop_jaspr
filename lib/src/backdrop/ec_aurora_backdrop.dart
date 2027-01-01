// ec_aurora_backdrop.dart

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

const Color _kDefaultAurora0 = Color.rgba(
  (EcSimAuroraDefaults.color0 >> 16) & 0xFF,
  (EcSimAuroraDefaults.color0 >> 8) & 0xFF,
  EcSimAuroraDefaults.color0 & 0xFF,
  ((EcSimAuroraDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultAurora1 = Color.rgba(
  (EcSimAuroraDefaults.color1 >> 16) & 0xFF,
  (EcSimAuroraDefaults.color1 >> 8) & 0xFF,
  EcSimAuroraDefaults.color1 & 0xFF,
  ((EcSimAuroraDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultAurora2 = Color.rgba(
  (EcSimAuroraDefaults.color2 >> 16) & 0xFF,
  (EcSimAuroraDefaults.color2 >> 8) & 0xFF,
  EcSimAuroraDefaults.color2 & 0xFF,
  ((EcSimAuroraDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Soft drifting aurora / ambient mesh-glow backdrop rendered on an SSR-safe
/// `<canvas>` using cached radial-gradient glow orbs.
class const EcAuroraBackdrop({
  super.key,

  /// Color palette for the drifting glow orbs. If empty, nothing is painted.
  final List<Color> colors = const [
    _kDefaultAurora0,
    _kDefaultAurora1,
    _kDefaultAurora2,
  ],

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `0.35`.
  @override final double opacity = EcSimAuroraDefaults.opacity,

  /// Orbital drift speed multiplier. Set to `0.0` for a static glow.
  final double speed = EcSimAuroraDefaults.speed,

  /// Soft feather radius controlling radial-gradient falloff around each orb.
  final double blurSigma = EcSimAuroraDefaults.blurSigma,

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
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(blurSigma >= 0.0, 'blurSigma must be non-negative.');

  @override
  State<EcAuroraBackdrop> createState() => _EcAuroraBackdropState();
}

class _EcAuroraBackdropState extends State<EcAuroraBackdrop>
    with EcBackdropCanvasMixin<EcAuroraBackdrop> {
  final EcSimAurora _sim = EcSimAurora();
  List<EcRgba> _rgbaColors = const [];
  List<String> _solidCssColors = const [];
  List<web.CanvasGradient>? _gradients;
  web.CanvasRenderingContext2D? _gradientCtx;
  double _cachedWidth = 0.0;
  double _cachedHeight = 0.0;
  double _cachedBlurSigma = -1.0;
  double _cachedGlowRadius = 0.0;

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

  void _syncColors() {
    _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
    _solidCssColors = [for (final c in _rgbaColors) c.toCss()];
    _gradients = null;
  }

  @override
  void initState() {
    super.initState();
    _syncColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcAuroraBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.colors != component.colors) {
      _syncColors();
    }
    if (oldComponent.blurSigma != component.blurSigma) {
      _gradients = null;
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
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset();
  }

  @override
  void onBackdropResize(double width, double height) {
    _gradients = null;
  }

  void _ensureGradients(
    web.CanvasRenderingContext2D ctx,
    double width,
    double height,
    double orbRadius,
  ) {
    if (_gradients != null &&
        identical(_gradientCtx, ctx) &&
        _cachedWidth == width &&
        _cachedHeight == height &&
        _cachedBlurSigma == component.blurSigma) {
      return;
    }
    _gradientCtx = ctx;
    _cachedWidth = width;
    _cachedHeight = height;
    _cachedBlurSigma = component.blurSigma;

    final glowRadius = EcSimAurora.glowRadiusFor(
      orbRadius,
      component.blurSigma,
    );
    _cachedGlowRadius = glowRadius;
    final stops = EcSimAurora.gradientStops(orbRadius, component.blurSigma);
    const mult = EcSimAuroraDefaults.gradientAlphaMultipliers;

    _gradients = List<web.CanvasGradient>.generate(_rgbaColors.length, (idx) {
      final base = _rgbaColors[idx];
      final grad = ctx.createRadialGradient(
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        glowRadius,
      );
      for (var s = 0; s < stops.length; s++) {
        grad.addColorStop(stops[s], base.toCss(mult[s]));
      }
      return grad;
    }, growable: false);
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    if (_rgbaColors.isEmpty) return;

    _sim.computeFrame(width: width, height: height, count: _rgbaColors.length);
    final orbRadius = _sim.orbRadius;
    final count = _sim.orbCount;
    final orbX = _sim.orbX;
    final orbY = _sim.orbY;
    final useBlur = component.blurSigma > 0.0;

    if (useBlur) {
      _ensureGradients(context, width, height, orbRadius);
    }

    for (var i = 0; i < count; i++) {
      final cx = orbX[i];
      final cy = orbY[i];
      context.save();
      context.translate(cx, cy);
      if (useBlur) {
        context.fillStyle = _gradients![i];
        context.beginPath();
        context.arc(0.0, 0.0, _cachedGlowRadius, 0.0, math.pi * 2.0);
        context.fill();
      } else {
        context.fillStyle = _solidCssColors[i].toJS;
        context.beginPath();
        context.arc(0.0, 0.0, orbRadius, 0.0, math.pi * 2.0);
        context.fill();
      }
      context.restore();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
