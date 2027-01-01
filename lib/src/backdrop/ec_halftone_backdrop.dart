// ec_halftone_backdrop.dart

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

const Color _kDefaultHalftone0 = Color.rgba(
  (EcSimHalftoneDefaults.color >> 16) & 0xFF,
  (EcSimHalftoneDefaults.color >> 8) & 0xFF,
  EcSimHalftoneDefaults.color & 0xFF,
  ((EcSimHalftoneDefaults.color >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultHalftone1 = Color.rgba(
  (EcSimHalftoneDefaults.secondaryColor >> 16) & 0xFF,
  (EcSimHalftoneDefaults.secondaryColor >> 8) & 0xFF,
  EcSimHalftoneDefaults.secondaryColor & 0xFF,
  ((EcSimHalftoneDefaults.secondaryColor >> 24) & 0xFF) / 255.0,
);

/// Dynamic halftone dot-matrix backdrop pulsing across a 2D interference wave.
class const EcHalftoneBackdrop({
  super.key,

  /// Center-to-center distance between dots in CSS pixels. Defaults to `18.0`.
  final double spacing = EcSimHalftoneDefaults.spacing,

  /// Minimum dot radius at wave troughs in CSS pixels. Defaults to `1.0`.
  final double minRadius = EcSimHalftoneDefaults.minRadius,

  /// Maximum dot radius at wave crests in CSS pixels. Defaults to `6.2`.
  final double maxRadius = EcSimHalftoneDefaults.maxRadius,

  /// Primary dot color at wave troughs.
  final Color color = _kDefaultHalftone0,

  /// Secondary dot color blended in at wave crests.
  final Color secondaryColor = _kDefaultHalftone1,

  /// Wave propagation speed multiplier. Set to `0.0` for static halftone.
  final double speed = EcSimHalftoneDefaults.speed,

  /// Spatial frequency of the 2D interference wave. Defaults to `0.022`.
  final double frequency = EcSimHalftoneDefaults.frequency,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimHalftoneDefaults.opacity,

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
    : assert(spacing >= 6.0, 'spacing must be at least 6.0.'),
      assert(minRadius >= 0.0, 'minRadius must be non-negative.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcHalftoneBackdrop> createState() => _EcHalftoneBackdropState();
}

class _EcHalftoneBackdropState extends State<EcHalftoneBackdrop>
    with EcBackdropCanvasMixin<EcHalftoneBackdrop> {
  final EcSimHalftone _sim = EcSimHalftone();
  late Float64List _bucketRadii;
  late List<String> _bucketColors;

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

  void _rebuildBuckets() {
    final c0 = ecParseColor(component.color);
    final c1 = ecParseColor(component.secondaryColor);
    _bucketRadii = Float64List(EcSimHalftone.bucketCount);
    _bucketColors = List<String>.generate(EcSimHalftone.bucketCount, (bucket) {
      final w = EcSimHalftone.bucketWave(bucket);
      _bucketRadii[bucket] =
          EcSimHalftone.bucketDiameter(
            bucket,
            minRadius: component.minRadius,
            maxRadius: component.maxRadius,
          ) *
          0.5;
      return c0.lerp(c1, w).toCss();
    }, growable: false);
  }

  @override
  void initState() {
    super.initState();
    _rebuildBuckets();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcHalftoneBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.color != component.color ||
        oldComponent.secondaryColor != component.secondaryColor ||
        oldComponent.minRadius != component.minRadius ||
        oldComponent.maxRadius != component.maxRadius) {
      _rebuildBuckets();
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
      spacing: component.spacing,
      minRadius: component.minRadius,
      maxRadius: component.maxRadius,
      frequency: component.frequency,
    );

    final packed = _sim.packedPoints;
    final counts = _sim.bucketCounts;
    final offsets = _sim.bucketOffsets;

    for (var b = 0; b < EcSimHalftone.bucketCount; b++) {
      final count = counts[b];
      if (count == 0) continue;
      final r = _bucketRadii[b];
      if (r <= 0.0) continue;
      final start = offsets[b];
      final end = start + count * 2;
      context.fillStyle = _bucketColors[b].toJS;
      context.beginPath();
      for (var i = start; i < end; i += 2) {
        final cx = packed[i];
        final cy = packed[i + 1];
        context.moveTo(cx + r, cy);
        context.arc(cx, cy, r, 0.0, math.pi * 2.0);
      }
      context.fill();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
