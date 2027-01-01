// ec_low_poly_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultLowPoly0 = Color.rgba(
  (EcSimLowPolyDefaults.color0 >> 16) & 0xFF,
  (EcSimLowPolyDefaults.color0 >> 8) & 0xFF,
  EcSimLowPolyDefaults.color0 & 0xFF,
  ((EcSimLowPolyDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultLowPoly1 = Color.rgba(
  (EcSimLowPolyDefaults.color1 >> 16) & 0xFF,
  (EcSimLowPolyDefaults.color1 >> 8) & 0xFF,
  EcSimLowPolyDefaults.color1 & 0xFF,
  ((EcSimLowPolyDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultLowPoly2 = Color.rgba(
  (EcSimLowPolyDefaults.color2 >> 16) & 0xFF,
  (EcSimLowPolyDefaults.color2 >> 8) & 0xFF,
  EcSimLowPolyDefaults.color2 & 0xFF,
  ((EcSimLowPolyDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Animated low-poly faceted triangular mesh backdrop rendered on `<canvas>`.
class const EcLowPolyBackdrop({
  super.key,

  /// Gradient color stops interpolated diagonally across the mesh.
  final List<Color> colors = const [
    _kDefaultLowPoly0,
    _kDefaultLowPoly1,
    _kDefaultLowPoly2,
  ],

  /// Approximate width/height of each grid cell in CSS pixels. Defaults to `72.0`.
  final double cellSize = EcSimLowPolyDefaults.cellSize,

  /// Vertex jitter factor relative to [cellSize] in `[0.0, 0.48]`.
  final double jitter = EcSimLowPolyDefaults.jitter,

  /// Vertex oscillation speed multiplier. Set to `0.0` for static facets.
  final double speed = EcSimLowPolyDefaults.speed,

  /// Directional facet lighting contrast in `[0.0, 0.5]`. Defaults to `0.18`.
  final double lightIntensity = EcSimLowPolyDefaults.lightIntensity,

  /// Deterministic random seed. Defaults to `53`.
  final int seed = EcSimLowPolyDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimLowPolyDefaults.opacity,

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
    : assert(cellSize > 0.0, 'cellSize must be positive.'),
      assert(
        jitter >= 0.0 && jitter <= 0.48,
        'jitter must be between 0.0 and 0.48.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        lightIntensity >= 0.0 && lightIntensity <= 0.5,
        'lightIntensity must be between 0.0 and 0.5.',
      ),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLowPolyBackdrop> createState() => _EcLowPolyBackdropState();
}

class _EcLowPolyBackdropState extends State<EcLowPolyBackdrop>
    with EcBackdropCanvasMixin<EcLowPolyBackdrop> {
  late final EcSimLowPoly _mesh;
  List<EcSimArgb> _argbColors = const [];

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
    _argbColors = [for (final c in component.colors) ecParseColor(c).toArgb()];
  }

  @override
  void initState() {
    super.initState();
    _mesh = EcSimLowPoly(seed: component.seed);
    _syncColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcLowPolyBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.seed != component.seed ||
        oldComponent.cellSize != component.cellSize ||
        oldComponent.jitter != component.jitter) {
      _mesh.reallocate(seed: component.seed);
    }
    if (oldComponent.colors != component.colors) {
      _syncColors();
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
    _mesh.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _mesh.reset(seed: component.seed);
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    if (_argbColors.isEmpty) return;
    _mesh.computeFrame(
      width: width,
      height: height,
      cellSize: component.cellSize,
      jitter: component.jitter,
      colors: _argbColors,
      lightIntensity: component.lightIntensity,
    );
    if (_mesh.cols == 0 || _mesh.rows == 0) return;

    final pos = _mesh.triPositions;
    final cols = _mesh.triColors;
    final triCount = cols.length ~/ 3;

    context.lineWidth = 0.6;
    context.lineJoin = 'round';
    for (var t = 0; t < triCount; t++) {
      final p = t * 6;
      final css = ecArgbToCss(EcSimArgb(cols[t * 3])).toJS;
      context.beginPath();
      context
        ..moveTo(pos[p], pos[p + 1])
        ..lineTo(pos[p + 2], pos[p + 3])
        ..lineTo(pos[p + 4], pos[p + 5])
        ..closePath();
      context.fillStyle = css;
      context.fill();
      // Slight matching stroke closes anti-aliasing hairlines between facets.
      context.strokeStyle = css;
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
