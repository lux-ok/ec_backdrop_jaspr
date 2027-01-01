// ec_radar_backdrop.dart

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

const Color _kDefaultRadarColor = Color.rgba(
  (EcSimRadarDefaults.color >> 16) & 0xFF,
  (EcSimRadarDefaults.color >> 8) & 0xFF,
  EcSimRadarDefaults.color & 0xFF,
  ((EcSimRadarDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Rotating radar sweep backdrop with concentric range rings and phosphor
/// persistence target blips.
class const EcRadarBackdrop({
  super.key,

  /// Primary radar phosphor tint color.
  final Color color = _kDefaultRadarColor,

  /// Number of concentric range rings. Must be positive. Defaults to `4`.
  final int ringCount = EcSimRadarDefaults.ringCount,

  /// Number of radar target blips inside the sweep radius. Defaults to `12`.
  final int blipCount = EcSimRadarDefaults.blipCount,

  /// Angular width of the trailing sweep wedge in radians. Defaults to `0.85`.
  final double sweepAngle = EcSimRadarDefaults.sweepAngle,

  /// Sweep rotation speed in radians per second. Defaults to `1.1`.
  final double speed = EcSimRadarDefaults.speed,

  /// Whether to draw subtle horizontal and vertical reticle crosshairs.
  final bool showCrosshair = EcSimRadarDefaults.showCrosshair,

  /// Deterministic random seed. Defaults to `127`.
  final int seed = EcSimRadarDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimRadarDefaults.opacity,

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
      assert(blipCount >= 0, 'blipCount must be non-negative.'),
      assert(
        sweepAngle > 0.0 && sweepAngle < math.pi * 2.0,
        'sweepAngle must be between 0 and 2*pi.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRadarBackdrop> createState() => _EcRadarBackdropState();
}

class _EcRadarBackdropState extends State<EcRadarBackdrop>
    with EcBackdropCanvasMixin<EcRadarBackdrop> {
  static const int _sweepSlices = 24;

  late EcSimRadar _sim;
  late EcRgba _rgbaColor;
  late String _ringColor;
  late String _crosshairColor;
  late String _beamColor;
  late List<String> _sweepSliceColors;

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
    _ringColor = _rgbaColor.toCss(0.24);
    _crosshairColor = _rgbaColor.toCss(0.16);
    _beamColor = _rgbaColor.toCss(0.85);
    _sweepSliceColors = List<String>.generate(_sweepSlices, (slice) {
      final t = (slice + 1) / _sweepSlices;
      return _rgbaColor.toCss(0.36 * t);
    }, growable: false);
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimRadar(blipCount: component.blipCount, seed: component.seed);
    _rebuildColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcRadarBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.blipCount != component.blipCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(blipCount: component.blipCount, seed: component.seed);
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
    _sim.computeFrame(width: width, height: height);

    final cx = _sim.centerX;
    final cy = _sim.centerY;
    final maxR = _sim.maxRadius;
    final rings = component.ringCount;

    // Concentric range rings.
    context.strokeStyle = _ringColor.toJS;
    context.lineWidth = 1.0;
    context.beginPath();
    for (var i = 1; i <= rings; i++) {
      final r = maxR * (i / rings);
      context.moveTo(cx + r, cy);
      context.arc(cx, cy, r, 0.0, math.pi * 2.0);
    }
    context.stroke();

    // Optional reticle crosshairs.
    if (component.showCrosshair) {
      context.strokeStyle = _crosshairColor.toJS;
      context.beginPath();
      context
        ..moveTo(cx - maxR, cy)
        ..lineTo(cx + maxR, cy)
        ..moveTo(cx, cy - maxR)
        ..lineTo(cx, cy + maxR);
      context.stroke();
    }

    // Trailing phosphor sweep wedge rendered as smooth angular slices for
    // universal browser compatibility.
    final sweep = component.sweepAngle;
    final startAngle = _sim.angle - sweep;
    final dAngle = sweep / _sweepSlices;
    for (var i = 0; i < _sweepSlices; i++) {
      final a0 = startAngle + i * dAngle;
      final a1 = a0 + dAngle + 0.002;
      context.fillStyle = _sweepSliceColors[i].toJS;
      context.beginPath();
      context.moveTo(cx, cy);
      context.arc(cx, cy, maxR, a0, a1);
      context.closePath();
      context.fill();
    }

    // Leading beam hairline.
    context.strokeStyle = _beamColor.toJS;
    context.lineWidth = 1.5;
    context.beginPath();
    context
      ..moveTo(cx, cy)
      ..lineTo(_sim.beamEndX, _sim.beamEndY);
    context.stroke();

    // Phosphor target blips.
    final n = _sim.blipCount;
    final bx = _sim.blipX;
    final by = _sim.blipY;
    final glow = _sim.blipGlow;
    final haloRadius = _sim.blipHaloRadius;
    for (var i = 0; i < n; i++) {
      final g = glow[i];
      if (g <= 0.0) continue;
      final px = bx[i];
      final py = by[i];

      context.fillStyle = _rgbaColor.toCss(g * 0.28).toJS;
      context.beginPath();
      context.arc(px, py, haloRadius[i], 0.0, math.pi * 2.0);
      context.fill();

      context.fillStyle = _rgbaColor.toCss(g).toJS;
      context.beginPath();
      context.arc(px, py, 2.6, 0.0, math.pi * 2.0);
      context.fill();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
