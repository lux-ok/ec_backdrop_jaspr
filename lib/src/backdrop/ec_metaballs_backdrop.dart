// ec_metaballs_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultMeta0 = Color.rgba(
  (EcSimMetaballsDefaults.color0 >> 16) & 0xFF,
  (EcSimMetaballsDefaults.color0 >> 8) & 0xFF,
  EcSimMetaballsDefaults.color0 & 0xFF,
  ((EcSimMetaballsDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultMeta1 = Color.rgba(
  (EcSimMetaballsDefaults.color1 >> 16) & 0xFF,
  (EcSimMetaballsDefaults.color1 >> 8) & 0xFF,
  EcSimMetaballsDefaults.color1 & 0xFF,
  ((EcSimMetaballsDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultMeta2 = Color.rgba(
  (EcSimMetaballsDefaults.color2 >> 16) & 0xFF,
  (EcSimMetaballsDefaults.color2 >> 8) & 0xFF,
  EcSimMetaballsDefaults.color2 & 0xFF,
  ((EcSimMetaballsDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Organic liquid-glass / lava-lamp metaballs backdrop powered by Marching
/// Squares iso-contouring from `ec_sim_dart`.
class const EcMetaballsBackdrop({
  super.key,

  /// Number of drifting metaball blobs. Must be positive. Defaults to `7`.
  final int ballCount = EcSimMetaballsDefaults.ballCount,

  /// Gradient colors painted across the merged liquid blobs.
  final List<Color> colors = const [
    _kDefaultMeta0,
    _kDefaultMeta1,
    _kDefaultMeta2,
  ],

  /// Minimum blob influence radius in CSS pixels. Defaults to `34.0`.
  final double minRadius = EcSimMetaballsDefaults.minRadius,

  /// Maximum blob influence radius in CSS pixels. Defaults to `66.0`.
  final double maxRadius = EcSimMetaballsDefaults.maxRadius,

  /// Marching Squares sampling cell size in CSS pixels. Defaults to `10.0`.
  final double resolution = EcSimMetaballsDefaults.resolution,

  /// Iso-surface potential threshold. Defaults to `1.0`.
  final double threshold = EcSimMetaballsDefaults.threshold,

  /// Whether to fill the metaballs (`true`) or stroke contours (`false`).
  final bool filled = EcSimMetaballsDefaults.filled,

  /// Contour stroke width when [filled] is `false`. Defaults to `2.0`.
  final double strokeWidth = EcSimMetaballsDefaults.strokeWidth,

  /// Blob drift speed multiplier. Set to `0.0` for static blobs.
  final double speed = EcSimMetaballsDefaults.speed,

  /// Deterministic random seed. Defaults to `71`.
  final int seed = EcSimMetaballsDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimMetaballsDefaults.opacity,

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
    : assert(ballCount > 0, 'ballCount must be positive.'),
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(resolution >= 6.0, 'resolution must be at least 6.0.'),
      assert(threshold > 0.0, 'threshold must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcMetaballsBackdrop> createState() => _EcMetaballsBackdropState();
}

class _EcMetaballsBackdropState extends State<EcMetaballsBackdrop>
    with EcBackdropCanvasMixin<EcMetaballsBackdrop> {
  late final EcSimMetaballs _sim;
  List<String> _cssColors = const [];
  web.CanvasGradient? _gradient;
  web.CanvasRenderingContext2D? _gradientCtx;
  double _cachedWidth = 0.0;
  double _cachedHeight = 0.0;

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
    _sim = EcSimMetaballs(
      count: component.ballCount,
      minRadius: component.minRadius,
      maxRadius: component.maxRadius,
      seed: component.seed,
    );
    _cssColors = [for (final c in component.colors) ecCssColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcMetaballsBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.ballCount != component.ballCount ||
        oldComponent.minRadius != component.minRadius ||
        oldComponent.maxRadius != component.maxRadius ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        count: component.ballCount,
        minRadius: component.minRadius,
        maxRadius: component.maxRadius,
        seed: component.seed,
      );
    }
    if (oldComponent.colors != component.colors) {
      _cssColors = [for (final c in component.colors) ecCssColor(c)];
      _gradient = null;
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
    _gradient = null;
  }

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: component.ballCount,
      minRadius: component.minRadius,
      maxRadius: component.maxRadius,
      seed: component.seed,
    );
  }

  web.CanvasGradient _ensureGradient(
    web.CanvasRenderingContext2D ctx,
    double width,
    double height,
  ) {
    if (_gradient != null &&
        identical(_gradientCtx, ctx) &&
        _cachedWidth == width &&
        _cachedHeight == height) {
      return _gradient!;
    }
    _gradientCtx = ctx;
    _cachedWidth = width;
    _cachedHeight = height;
    final grad = ctx.createLinearGradient(0.0, 0.0, width, height);
    final n = _cssColors.length;
    for (var i = 0; i < n; i++) {
      grad.addColorStop(i / (n - 1), _cssColors[i]);
    }
    _gradient = grad;
    return grad;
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
      resolution: component.resolution,
    );

    final cols = _sim.cols;
    final rows = _sim.rows;
    final stride = _sim.stride;
    final stepX = _sim.stepX;
    final stepY = _sim.stepY;
    final field = _sim.field;
    final polyX = _sim.polyX;
    final polyY = _sim.polyY;
    final thr = component.threshold;
    final filled = component.filled;

    context.beginPath();
    for (var r = 0; r < rows; r++) {
      final y0 = r * stepY;
      final y1 = y0 + stepY;
      final row0 = r * stride;
      final row1 = row0 + stride;

      for (var c = 0; c < cols; c++) {
        final x0 = c * stepX;
        final x1 = x0 + stepX;
        final v00 = field[row0 + c];
        final v10 = field[row0 + c + 1];
        final v11 = field[row1 + c + 1];
        final v01 = field[row1 + c];

        if (filled) {
          final pCount = ecMathMarchingCellPolygon(
            x0: x0,
            y0: y0,
            x1: x1,
            y1: y1,
            v00: v00,
            v10: v10,
            v11: v11,
            v01: v01,
            threshold: thr,
            outX: polyX,
            outY: polyY,
          );
          if (pCount >= 3) {
            context.moveTo(polyX[0], polyY[0]);
            for (var k = 1; k < pCount; k++) {
              context.lineTo(polyX[k], polyY[k]);
            }
            context.closePath();
          }
        } else {
          final eCount = ecMathMarchingCellSegments(
            x0: x0,
            y0: y0,
            x1: x1,
            y1: y1,
            v00: v00,
            v10: v10,
            v11: v11,
            v01: v01,
            threshold: thr,
            outX: polyX,
            outY: polyY,
          );
          if (eCount >= 2) {
            context
              ..moveTo(polyX[0], polyY[0])
              ..lineTo(polyX[1], polyY[1]);
          }
          if (eCount == 4) {
            context
              ..moveTo(polyX[2], polyY[2])
              ..lineTo(polyX[3], polyY[3]);
          }
        }
      }
    }

    if (filled) {
      context.fillStyle = _cssColors.length == 1
          ? _cssColors[0].toJS
          : _ensureGradient(context, width, height);
      context.fill();
    } else {
      context.strokeStyle = _cssColors.length == 1
          ? _cssColors[0].toJS
          : _ensureGradient(context, width, height);
      context.lineWidth = component.strokeWidth;
      context.lineCap = 'round';
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
