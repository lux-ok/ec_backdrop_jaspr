// ec_plexus_backdrop.dart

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

const Color _kDefaultPlexusNode = Color.rgba(
  (EcSimPlexusDefaults.nodeColor >> 16) & 0xFF,
  (EcSimPlexusDefaults.nodeColor >> 8) & 0xFF,
  EcSimPlexusDefaults.nodeColor & 0xFF,
  ((EcSimPlexusDefaults.nodeColor >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultPlexusLine = Color.rgba(
  (EcSimPlexusDefaults.lineColor >> 16) & 0xFF,
  (EcSimPlexusDefaults.lineColor >> 8) & 0xFF,
  EcSimPlexusDefaults.lineColor & 0xFF,
  ((EcSimPlexusDefaults.lineColor >> 24) & 0xFF) / 255.0,
);

/// Drifting constellation / plexus network backdrop with proximity-faded edges.
class const EcPlexusBackdrop({
  super.key,

  /// Number of network nodes. Must be positive. Defaults to `55`.
  final int nodeCount = EcSimPlexusDefaults.nodeCount,

  /// Maximum connecting edge distance in CSS pixels. Defaults to `110.0`.
  final double maxDistance = EcSimPlexusDefaults.maxDistance,

  /// Color of circular node dots.
  final Color nodeColor = _kDefaultPlexusNode,

  /// Base color of connecting edges.
  final Color lineColor = _kDefaultPlexusLine,

  /// Radius of each node dot in CSS pixels. Defaults to `2.2`.
  final double nodeRadius = EcSimPlexusDefaults.nodeRadius,

  /// Stroke width of connecting edges in CSS pixels. Defaults to `1.0`.
  final double strokeWidth = EcSimPlexusDefaults.strokeWidth,

  /// Node drift speed multiplier. Set to `0.0` for a static network.
  final double speed = EcSimPlexusDefaults.speed,

  /// Deterministic random seed. Defaults to `41`.
  final int seed = EcSimPlexusDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimPlexusDefaults.opacity,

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
    : assert(nodeCount > 0, 'nodeCount must be positive.'),
      assert(maxDistance > 0.0, 'maxDistance must be positive.'),
      assert(nodeRadius > 0.0, 'nodeRadius must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcPlexusBackdrop> createState() => _EcPlexusBackdropState();
}

class _EcPlexusBackdropState extends State<EcPlexusBackdrop>
    with EcBackdropCanvasMixin<EcPlexusBackdrop> {
  late final EcSimPlexus _sim;
  late String _nodeCssColor;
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

  void _rebuildColors() {
    _nodeCssColor = ecCssColor(component.nodeColor);
    final line = ecParseColor(component.lineColor);
    _bucketColors = List<String>.generate(
      EcSimPlexus.bucketCount,
      (bucket) => line.toCss(EcSimPlexus.bucketAlphaFactor(bucket)),
      growable: false,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimPlexus(count: component.nodeCount, seed: component.seed);
    _rebuildColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcPlexusBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.nodeCount != component.nodeCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(count: component.nodeCount, seed: component.seed);
    }
    if (oldComponent.nodeColor != component.nodeColor ||
        oldComponent.lineColor != component.lineColor) {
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
    _sim.reset(count: component.nodeCount, seed: component.seed);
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
      maxDistance: component.maxDistance,
    );

    context.lineWidth = component.strokeWidth;
    context.lineCap = 'round';
    final edgeBuffers = _sim.bucketEdges;
    for (var b = 0; b < EcSimPlexus.bucketCount; b++) {
      final edgeBuf = edgeBuffers[b];
      final floatCount = edgeBuf.floatCount;
      if (floatCount == 0) continue;
      final buf = edgeBuf.data;
      context.beginPath();
      for (var i = 0; i < floatCount; i += 4) {
        context
          ..moveTo(buf[i], buf[i + 1])
          ..lineTo(buf[i + 2], buf[i + 3]);
      }
      context.strokeStyle = _bucketColors[b].toJS;
      context.stroke();
    }

    final pts = _sim.pointBuffer;
    final r = component.nodeRadius;
    context.fillStyle = _nodeCssColor.toJS;
    context.beginPath();
    for (var i = 0; i < pts.length; i += 2) {
      final cx = pts[i];
      final cy = pts[i + 1];
      context.moveTo(cx + r, cy);
      context.arc(cx, cy, r, 0.0, math.pi * 2.0);
    }
    context.fill();
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
