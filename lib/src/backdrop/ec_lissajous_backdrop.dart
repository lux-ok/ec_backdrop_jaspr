// ec_lissajous_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultLiss0 = Color.rgba(
  (EcSimLissajousDefaults.color0 >> 16) & 0xFF,
  (EcSimLissajousDefaults.color0 >> 8) & 0xFF,
  EcSimLissajousDefaults.color0 & 0xFF,
  ((EcSimLissajousDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultLiss1 = Color.rgba(
  (EcSimLissajousDefaults.color1 >> 16) & 0xFF,
  (EcSimLissajousDefaults.color1 >> 8) & 0xFF,
  EcSimLissajousDefaults.color1 & 0xFF,
  ((EcSimLissajousDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultLiss2 = Color.rgba(
  (EcSimLissajousDefaults.color2 >> 16) & 0xFF,
  (EcSimLissajousDefaults.color2 >> 8) & 0xFF,
  EcSimLissajousDefaults.color2 & 0xFF,
  ((EcSimLissajousDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Mathematical Lissajous / Harmonograph glowing silk-ribbon backdrop.
class const EcLissajousBackdrop({
  super.key,

  /// Color palette cycled across the layered harmonic ribbons.
  final List<Color> colors = const [
    _kDefaultLiss0,
    _kDefaultLiss1,
    _kDefaultLiss2,
  ],

  /// Number of phase-shifted ribbons to layer. Must be positive.
  /// Defaults to `4`.
  final int ribbonCount = EcSimLissajousDefaults.ribbonCount,

  /// Horizontal harmonic frequency multiplier. Defaults to `3.0`.
  final double freqX = EcSimLissajousDefaults.freqX,

  /// Vertical harmonic frequency multiplier. Defaults to `2.0`.
  final double freqY = EcSimLissajousDefaults.freqY,

  /// Stroke width of each ribbon in CSS pixels. Defaults to `1.6`.
  final double strokeWidth = EcSimLissajousDefaults.strokeWidth,

  /// Phase drift speed multiplier. Set to `0.0` for static ribbons.
  final double speed = EcSimLissajousDefaults.speed,

  /// Number of curve samples per ribbon. Must be `>= 16`. Defaults to `180`.
  final int samples = EcSimLissajousDefaults.samples,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimLissajousDefaults.opacity,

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
    : assert(ribbonCount > 0, 'ribbonCount must be positive.'),
      assert(freqX > 0.0, 'freqX must be positive.'),
      assert(freqY > 0.0, 'freqY must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(samples >= 16, 'samples must be at least 16.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLissajousBackdrop> createState() => _EcLissajousBackdropState();
}

class _EcLissajousBackdropState extends State<EcLissajousBackdrop>
    with EcBackdropCanvasMixin<EcLissajousBackdrop> {
  final EcSimLissajous _sim = EcSimLissajous();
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
    _cssColors = [for (final c in component.colors) ecCssColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcLissajousBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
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
    if (_cssColors.isEmpty) return;

    _sim.computeFrame(
      width: width,
      height: height,
      ribbonCount: component.ribbonCount,
      freqX: component.freqX,
      freqY: component.freqY,
      samples: component.samples,
    );

    context.lineWidth = component.strokeWidth;
    context.lineCap = 'round';
    context.lineJoin = 'round';

    final rCount = _sim.ribbonCount;
    final pts = _sim.pointsPerRibbon;
    final rx = _sim.ribbonX;
    final ry = _sim.ribbonY;

    for (var r = 0; r < rCount; r++) {
      final base = r * pts;
      context.beginPath();
      context.moveTo(rx[base], ry[base]);
      for (var i = 1; i < pts; i++) {
        context.lineTo(rx[base + i], ry[base + i]);
      }
      context.strokeStyle = _cssColors[r % _cssColors.length].toJS;
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
