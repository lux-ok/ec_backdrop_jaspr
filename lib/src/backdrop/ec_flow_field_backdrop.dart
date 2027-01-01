// ec_flow_field_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultFlow0 = Color.rgba(
  (EcSimFlowFieldDefaults.color0 >> 16) & 0xFF,
  (EcSimFlowFieldDefaults.color0 >> 8) & 0xFF,
  EcSimFlowFieldDefaults.color0 & 0xFF,
  ((EcSimFlowFieldDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultFlow1 = Color.rgba(
  (EcSimFlowFieldDefaults.color1 >> 16) & 0xFF,
  (EcSimFlowFieldDefaults.color1 >> 8) & 0xFF,
  EcSimFlowFieldDefaults.color1 & 0xFF,
  ((EcSimFlowFieldDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultFlow2 = Color.rgba(
  (EcSimFlowFieldDefaults.color2 >> 16) & 0xFF,
  (EcSimFlowFieldDefaults.color2 >> 8) & 0xFF,
  EcSimFlowFieldDefaults.color2 & 0xFF,
  ((EcSimFlowFieldDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Flowing silk-ribbon particle backdrop driven by a 2D smooth-noise vector
/// field.
class const EcFlowFieldBackdrop({
  super.key,

  /// Number of flowing ribbon particles. Must be positive. Defaults to `90`.
  final int particleCount = EcSimFlowFieldDefaults.particleCount,

  /// Number of stored trail points per particle. Must be `>= 2`.
  /// Defaults to `12`.
  final int trailLength = EcSimFlowFieldDefaults.trailLength,

  /// Color palette assigned across ribbons.
  final List<Color> colors = const [
    _kDefaultFlow0,
    _kDefaultFlow1,
    _kDefaultFlow2,
  ],

  /// Stroke width of each flow ribbon in CSS pixels. Defaults to `1.6`.
  final double strokeWidth = EcSimFlowFieldDefaults.strokeWidth,

  /// Flow velocity multiplier. Set to `0.0` for frozen ribbons.
  final double speed = EcSimFlowFieldDefaults.speed,

  /// Spatial frequency of the 2D noise field. Defaults to `0.0035`.
  final double noiseScale = EcSimFlowFieldDefaults.noiseScale,

  /// Deterministic random seed. Defaults to `19`.
  final int seed = EcSimFlowFieldDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimFlowFieldDefaults.opacity,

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
    : assert(particleCount > 0, 'particleCount must be positive.'),
      assert(trailLength >= 2, 'trailLength must be at least 2.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFlowFieldBackdrop> createState() => _EcFlowFieldBackdropState();
}

class _EcFlowFieldBackdropState extends State<EcFlowFieldBackdrop>
    with EcBackdropCanvasMixin<EcFlowFieldBackdrop> {
  late final EcSimFlowField _sim;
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
    _sim = EcSimFlowField(
      particleCount: component.particleCount,
      trailLength: component.trailLength,
      colorCount: component.colors.length,
      seed: component.seed,
      noiseScale: component.noiseScale,
    );
    _cssColors = [for (final c in component.colors) ecCssColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcFlowFieldBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.particleCount != component.particleCount ||
        oldComponent.trailLength != component.trailLength ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        particleCount: component.particleCount,
        trailLength: component.trailLength,
        colorCount: component.colors.length,
        seed: component.seed,
        noiseScale: component.noiseScale,
      );
    } else if (oldComponent.colors.length != component.colors.length) {
      _sim.reassignColors(component.colors.length, component.seed);
    }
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
  void onBackdropResize(double width, double height) {
    _sim.ensureSize(width, height, noiseScale: component.noiseScale);
  }

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed, noiseScale: component.noiseScale);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      particleCount: component.particleCount,
      trailLength: component.trailLength,
      colorCount: component.colors.length,
      seed: component.seed,
      noiseScale: component.noiseScale,
    );
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    if (_cssColors.isEmpty) return;
    _sim.ensureSize(width, height, noiseScale: component.noiseScale);

    final pCount = _sim.particleCount;
    final tLen = _sim.trailLength;
    final trailX = _sim.trailX;
    final trailY = _sim.trailY;
    final trailHead = _sim.trailHead;
    final trailCount = _sim.trailCount;
    final colorIndex = _sim.colorIndex;
    final cLen = _cssColors.length;

    context.lineWidth = component.strokeWidth;
    context.lineCap = 'round';
    context.lineJoin = 'round';

    for (var c = 0; c < cLen; c++) {
      context.beginPath();
      var hasAny = false;
      for (var i = 0; i < pCount; i++) {
        if (colorIndex[i] % cLen != c) continue;
        final count = trailCount[i];
        if (count < 2) continue;
        hasAny = true;

        final base = i * tLen;
        final oldest = (trailHead[i] - count + 1 + tLen) % tLen;
        context.moveTo(trailX[base + oldest], trailY[base + oldest]);
        for (var k = 1; k < count; k++) {
          final idx = (oldest + k) % tLen;
          context.lineTo(trailX[base + idx], trailY[base + idx]);
        }
      }
      if (hasAny) {
        context.strokeStyle = _cssColors[c].toJS;
        context.stroke();
      }
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
