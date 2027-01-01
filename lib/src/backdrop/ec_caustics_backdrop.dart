// ec_caustics_backdrop.dart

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

const Color _kDefaultCausticsColor = Color.rgba(
  (EcSimCausticsDefaults.color >> 16) & 0xFF,
  (EcSimCausticsDefaults.color >> 8) & 0xFF,
  EcSimCausticsDefaults.color & 0xFF,
  ((EcSimCausticsDefaults.color >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultCausticsHighlight = Color.rgba(
  (EcSimCausticsDefaults.highlightColor >> 16) & 0xFF,
  (EcSimCausticsDefaults.highlightColor >> 8) & 0xFF,
  EcSimCausticsDefaults.highlightColor & 0xFF,
  ((EcSimCausticsDefaults.highlightColor >> 24) & 0xFF) / 255.0,
);

/// Shimmering underwater Voronoi caustics light-web backdrop rendered via an
/// offscreen `ImageData` buffer smoothly upscaled onto `<canvas>`.
class const EcCausticsBackdrop({
  super.key,

  /// Number of orbiting Voronoi caustic cells. Must be `>= 3`.
  /// Defaults to `18`.
  final int cellCount = EcSimCausticsDefaults.cellCount,

  /// Mid-tone caustic filament tint color.
  final Color color = _kDefaultCausticsColor,

  /// Peak highlight color along the brightest caustic ridges.
  final Color highlightColor = _kDefaultCausticsHighlight,

  /// Mesh sampling spacing in CSS pixels. Must be `>= 8.0`. Defaults to `22.0`.
  final double resolution = EcSimCausticsDefaults.resolution,

  /// Caustic shimmer speed multiplier. Set to `0.0` for static caustics.
  final double speed = EcSimCausticsDefaults.speed,

  /// Brightness / contrast multiplier for caustic ridges. Defaults to `1.0`.
  final double intensity = EcSimCausticsDefaults.intensity,

  /// Deterministic random seed. Defaults to `83`.
  final int seed = EcSimCausticsDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimCausticsDefaults.opacity,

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
    : assert(cellCount >= 3, 'cellCount must be at least 3.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(intensity > 0.0, 'intensity must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcCausticsBackdrop> createState() => _EcCausticsBackdropState();
}

class _EcCausticsBackdropState extends State<EcCausticsBackdrop>
    with EcBackdropCanvasMixin<EcCausticsBackdrop> {
  late final EcSimCaustics _sim;
  late EcSimArgb _argbColor;
  late EcSimArgb _argbHighlight;

  web.HTMLCanvasElement? _offscreen;
  web.CanvasRenderingContext2D? _offCtx;
  Uint8ClampedList _pixels = Uint8ClampedList(0);
  int _offW = 0;
  int _offH = 0;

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
    _sim = EcSimCaustics(cellCount: component.cellCount, seed: component.seed);
    _argbColor = ecParseColor(component.color).toArgb();
    _argbHighlight = ecParseColor(component.highlightColor).toArgb();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcCausticsBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.cellCount != component.cellCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(cellCount: component.cellCount, seed: component.seed);
    }
    if (oldComponent.color != component.color) {
      _argbColor = ecParseColor(component.color).toArgb();
    }
    if (oldComponent.highlightColor != component.highlightColor) {
      _argbHighlight = ecParseColor(component.highlightColor).toArgb();
    }
    updateBackdropPlayback(
      oldController: oldComponent.controller,
      oldOpacity: oldComponent.opacity,
    );
  }

  @override
  void dispose() {
    _offscreen = null;
    _offCtx = null;
    _pixels = Uint8ClampedList(0);
    _offW = 0;
    _offH = 0;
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
    _sim.reset(cellCount: component.cellCount, seed: component.seed);
  }

  void _ensureOffscreen(int w, int h) {
    if (_offscreen != null && _offCtx != null && _offW == w && _offH == h) {
      return;
    }
    final canvas =
        web.document.createElement('canvas') as web.HTMLCanvasElement;
    canvas.width = w;
    canvas.height = h;
    _offscreen = canvas;
    _offCtx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    _pixels = Uint8ClampedList(w * h * 4);
    _offW = w;
    _offH = h;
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
      resolution: component.resolution,
      color: _argbColor,
      highlightColor: _argbHighlight,
      intensity: component.intensity,
    );
    if (_sim.cols == 0 || _sim.rows == 0) return;

    final w = _sim.cols + 1;
    final h = _sim.rows + 1;
    _ensureOffscreen(w, h);
    final offCtx = _offCtx;
    final offscreen = _offscreen;
    if (offCtx == null || offscreen == null) return;

    final colors = _sim.colors;
    final px = _pixels;
    final vCount = w * h;
    var p = 0;
    for (var v = 0; v < vCount; v++) {
      final argb = colors[v];
      px[p++] = (argb >> 16) & 0xFF;
      px[p++] = (argb >> 8) & 0xFF;
      px[p++] = argb & 0xFF;
      px[p++] = (argb >> 24) & 0xFF;
    }

    final imgData = web.ImageData(px.toJS, w, h.toJS);
    offCtx.putImageData(imgData, 0, 0);

    context.imageSmoothingEnabled = true;
    context.drawImage(offscreen, 0.0, 0.0, width, height);
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
