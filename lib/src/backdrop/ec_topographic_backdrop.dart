// ec_topographic_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultTopoColor = Color.rgba(
  (EcSimTopographicDefaults.color >> 16) & 0xFF,
  (EcSimTopographicDefaults.color >> 8) & 0xFF,
  EcSimTopographicDefaults.color & 0xFF,
  ((EcSimTopographicDefaults.color >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultTopoIndexColor = Color.rgba(
  (EcSimTopographicDefaults.indexColor >> 16) & 0xFF,
  (EcSimTopographicDefaults.indexColor >> 8) & 0xFF,
  EcSimTopographicDefaults.indexColor & 0xFF,
  ((EcSimTopographicDefaults.indexColor >> 24) & 0xFF) / 255.0,
);

/// Animated topographic map contour-lines backdrop powered by Marching Squares.
class const EcTopographicBackdrop({
  super.key,

  /// Color of standard elevation contour lines.
  final Color color = _kDefaultTopoColor,

  /// Accent color of major index contours (every 3rd elevation band).
  final Color indexColor = _kDefaultTopoIndexColor,

  /// Number of elevation contour bands. Must be positive. Defaults to `7`.
  final int levelCount = EcSimTopographicDefaults.levelCount,

  /// Marching Squares sampling cell size in CSS pixels. Defaults to `18.0`.
  final double resolution = EcSimTopographicDefaults.resolution,

  /// Spatial frequency of the 2D elevation noise field. Defaults to `0.0045`.
  final double noiseScale = EcSimTopographicDefaults.noiseScale,

  /// Base stroke width of minor contour lines in CSS pixels. Defaults to `1.0`.
  final double strokeWidth = EcSimTopographicDefaults.strokeWidth,

  /// Drift speed multiplier. Set to `0.0` for static contours. Defaults to `0.35`.
  final double speed = EcSimTopographicDefaults.speed,

  /// Deterministic random seed. Defaults to `97`.
  final int seed = EcSimTopographicDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimTopographicDefaults.opacity,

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
    : assert(levelCount > 0, 'levelCount must be positive.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcTopographicBackdrop> createState() => _EcTopographicBackdropState();
}

class _EcTopographicBackdropState extends State<EcTopographicBackdrop>
    with EcBackdropCanvasMixin<EcTopographicBackdrop> {
  final EcSimTopographic _sim = EcSimTopographic();
  late String _minorCss;
  late String _indexCss;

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
    _minorCss = ecCssColor(component.color);
    _indexCss = ecCssColor(component.indexColor);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcTopographicBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.color != component.color) {
      _minorCss = ecCssColor(component.color);
    }
    if (oldComponent.indexColor != component.indexColor) {
      _indexCss = ecCssColor(component.indexColor);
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
      levelCount: component.levelCount,
      resolution: component.resolution,
      noiseScale: component.noiseScale,
      seed: component.seed,
    );

    context.lineCap = 'round';

    final minorSegs = _sim.minorSegments;
    final minorCount = _sim.minorFloatCount;
    if (minorCount > 0) {
      context.beginPath();
      for (var i = 0; i < minorCount; i += 4) {
        context
          ..moveTo(minorSegs[i], minorSegs[i + 1])
          ..lineTo(minorSegs[i + 2], minorSegs[i + 3]);
      }
      context.strokeStyle = _minorCss.toJS;
      context.lineWidth = component.strokeWidth;
      context.stroke();
    }

    final indexSegs = _sim.indexSegments;
    final indexCount = _sim.indexFloatCount;
    if (indexCount > 0) {
      context.beginPath();
      for (var i = 0; i < indexCount; i += 4) {
        context
          ..moveTo(indexSegs[i], indexSegs[i + 1])
          ..lineTo(indexSegs[i + 2], indexSegs[i + 3]);
      }
      context.strokeStyle = _indexCss.toJS;
      context.lineWidth = component.strokeWidth * 1.45;
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
