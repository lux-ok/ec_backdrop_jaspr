// ec_bokeh_backdrop.dart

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

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcBokehShape;

const Color _kDefaultBokeh0 = Color.rgba(
  (EcSimBokehDefaults.color0 >> 16) & 0xFF,
  (EcSimBokehDefaults.color0 >> 8) & 0xFF,
  EcSimBokehDefaults.color0 & 0xFF,
  ((EcSimBokehDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultBokeh1 = Color.rgba(
  (EcSimBokehDefaults.color1 >> 16) & 0xFF,
  (EcSimBokehDefaults.color1 >> 8) & 0xFF,
  EcSimBokehDefaults.color1 & 0xFF,
  ((EcSimBokehDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultBokeh2 = Color.rgba(
  (EcSimBokehDefaults.color2 >> 16) & 0xFF,
  (EcSimBokehDefaults.color2 >> 8) & 0xFF,
  EcSimBokehDefaults.color2 & 0xFF,
  ((EcSimBokehDefaults.color2 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultBokeh3 = Color.rgba(
  (EcSimBokehDefaults.color3 >> 16) & 0xFF,
  (EcSimBokehDefaults.color3 >> 8) & 0xFF,
  EcSimBokehDefaults.color3 & 0xFF,
  ((EcSimBokehDefaults.color3 >> 24) & 0xFF) / 255.0,
);

/// Shallow depth-of-field lens bokeh backdrop with soft-rim discs or hexagons.
class const EcBokehBackdrop({
  super.key,

  /// Number of bokeh light discs. Must be positive. Defaults to `24`.
  final int count = EcSimBokehDefaults.count,

  /// Color palette assigned across bokeh discs.
  final List<Color> colors = const [
    _kDefaultBokeh0,
    _kDefaultBokeh1,
    _kDefaultBokeh2,
    _kDefaultBokeh3,
  ],

  /// Aperture shape of each bokeh disc. Defaults to [EcBokehShape.circle].
  final EcBokehShape shape = EcSimBokehDefaults.shape,

  /// Minimum disc radius in CSS pixels. Defaults to `18.0`.
  final double minRadius = EcSimBokehDefaults.minRadius,

  /// Maximum disc radius in CSS pixels. Defaults to `56.0`.
  final double maxRadius = EcSimBokehDefaults.maxRadius,

  /// Drift and breathing speed multiplier. Set to `0.0` for static bokeh.
  final double speed = EcSimBokehDefaults.speed,

  /// Deterministic random seed. Defaults to `101`.
  final int seed = EcSimBokehDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimBokehDefaults.opacity,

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
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBokehBackdrop> createState() => _EcBokehBackdropState();
}

class _EcBokehBackdropState extends State<EcBokehBackdrop>
    with EcBackdropCanvasMixin<EcBokehBackdrop> {
  late final EcSimBokeh _sim;
  List<EcRgba> _rgbaColors = const [];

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
    _sim = EcSimBokeh(
      count: component.count,
      colorCount: component.colors.length,
      minRadius: component.minRadius,
      maxRadius: component.maxRadius,
      seed: component.seed,
    );
    _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcBokehBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.count != component.count ||
        oldComponent.minRadius != component.minRadius ||
        oldComponent.maxRadius != component.maxRadius ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        count: component.count,
        colorCount: component.colors.length,
        minRadius: component.minRadius,
        maxRadius: component.maxRadius,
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
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: component.count,
      colorCount: component.colors.length,
      minRadius: component.minRadius,
      maxRadius: component.maxRadius,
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
    _sim.computeFrame(width: width, height: height);

    final n = _sim.count;
    final x = _sim.x;
    final y = _sim.y;
    final renderRadius = _sim.renderRadius;
    final renderAlphaFactor = _sim.renderAlphaFactor;
    final renderRimStrokeWidth = _sim.renderRimStrokeWidth;
    final rotation = _sim.rotation;
    final colorIndex = _sim.colorIndex;
    final hexX = _sim.hexX;
    final hexY = _sim.hexY;
    final cLen = _rgbaColors.length;

    for (var i = 0; i < n; i++) {
      final base = _rgbaColors[colorIndex[i] % cLen];
      final r = renderRadius[i];
      final factor = renderAlphaFactor[i];
      final fillCss = base.toCss(factor).toJS;
      final rimCss = base.toCss(factor * 1.65).toJS;

      context.fillStyle = fillCss;
      context.strokeStyle = rimCss;
      context.lineWidth = renderRimStrokeWidth[i];

      switch (component.shape) {
        case EcBokehShape.circle:
          context.beginPath();
          context.arc(x[i], y[i], r, 0.0, math.pi * 2.0);
          context.fill();
          context.beginPath();
          context.arc(x[i], y[i], r * 0.96, 0.0, math.pi * 2.0);
          context.stroke();
        case EcBokehShape.hexagon:
          EcSimBokeh.writeHexagonVertices(
            x[i],
            y[i],
            r,
            rotation[i],
            hexX,
            hexY,
          );
          context.beginPath();
          context.moveTo(hexX[0], hexY[0]);
          for (var k = 1; k < 6; k++) {
            context.lineTo(hexX[k], hexY[k]);
          }
          context.closePath();
          context.fill();
          context.stroke();
      }
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
