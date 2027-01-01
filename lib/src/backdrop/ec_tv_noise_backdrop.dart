// ec_tv_noise_backdrop.dart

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

const Color _kDefaultTvBright = Color.rgba(
  (EcSimTvNoiseDefaults.brightColor >> 16) & 0xFF,
  (EcSimTvNoiseDefaults.brightColor >> 8) & 0xFF,
  EcSimTvNoiseDefaults.brightColor & 0xFF,
  ((EcSimTvNoiseDefaults.brightColor >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultTvDim = Color.rgba(
  (EcSimTvNoiseDefaults.dimColor >> 16) & 0xFF,
  (EcSimTvNoiseDefaults.dimColor >> 8) & 0xFF,
  EcSimTvNoiseDefaults.dimColor & 0xFF,
  ((EcSimTvNoiseDefaults.dimColor >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultTvScanline = Color.rgba(
  (EcSimTvNoiseDefaults.scanlineColor >> 16) & 0xFF,
  (EcSimTvNoiseDefaults.scanlineColor >> 8) & 0xFF,
  EcSimTvNoiseDefaults.scanlineColor & 0xFF,
  ((EcSimTvNoiseDefaults.scanlineColor >> 24) & 0xFF) / 255.0,
);

/// Vintage CRT television static noise and scanline backdrop rendered on
/// `<canvas>`.
class const EcTvNoiseBackdrop({
  super.key,

  /// Target noise refresh rate in frames per second. Set to `0.0` for static.
  final double fps = EcSimTvNoiseDefaults.fps,

  /// Noise point density multiplier relative to viewport area. Defaults to `1.0`.
  final double density = EcSimTvNoiseDefaults.density,

  /// Size of each noise speck in CSS pixels. Defaults to `1.6`.
  final double pointSize = EcSimTvNoiseDefaults.pointSize,

  /// Color of bright static speckles.
  final Color brightColor = _kDefaultTvBright,

  /// Color of dark static speckles.
  final Color dimColor = _kDefaultTvDim,

  /// Color of horizontal CRT scanlines when [showScanlines] is `true`.
  final Color scanlineColor = _kDefaultTvScanline,

  /// Vertical distance between consecutive scanlines in CSS pixels.
  final double scanlineSpacing = EcSimTvNoiseDefaults.scanlineSpacing,

  /// Whether to draw horizontal CRT scanlines over the noise.
  final bool showScanlines = EcSimTvNoiseDefaults.showScanlines,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimTvNoiseDefaults.opacity,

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
    : assert(fps >= 0.0, 'fps must be non-negative.'),
      assert(density > 0.0, 'density must be positive.'),
      assert(pointSize > 0.0, 'pointSize must be positive.'),
      assert(scanlineSpacing > 0.0, 'scanlineSpacing must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcTvNoiseBackdrop> createState() => _EcTvNoiseBackdropState();
}

class _EcTvNoiseBackdropState extends State<EcTvNoiseBackdrop>
    with EcBackdropCanvasMixin<EcTvNoiseBackdrop> {
  final EcSimTvNoise _sim = EcSimTvNoise();
  late String _brightCss;
  late String _dimCss;
  late String _scanlineCss;

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate => component.fps > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  @override
  void initState() {
    super.initState();
    _brightCss = ecCssColor(component.brightColor);
    _dimCss = ecCssColor(component.dimColor);
    _scanlineCss = ecCssColor(component.scanlineColor);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcTvNoiseBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.brightColor != component.brightColor) {
      _brightCss = ecCssColor(component.brightColor);
    }
    if (oldComponent.dimColor != component.dimColor) {
      _dimCss = ecCssColor(component.dimColor);
    }
    if (oldComponent.scanlineColor != component.scanlineColor) {
      _scanlineCss = ecCssColor(component.scanlineColor);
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
    _sim.step(dt, fps: component.fps);
  }

  @override
  void onBackdropReset() {
    _sim.reset();
  }

  static void _drawSpecks(
    web.CanvasRenderingContext2D ctx,
    Float32List pts,
    double size,
    String cssColor,
  ) {
    if (pts.isEmpty) return;
    final half = size * 0.5;
    ctx.fillStyle = cssColor.toJS;
    ctx.beginPath();
    for (var i = 0; i < pts.length; i += 2) {
      ctx.rect(pts[i] - half, pts[i + 1] - half, size, size);
    }
    ctx.fill();
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    _sim.computeFrame(width: width, height: height, density: component.density);

    _drawSpecks(context, _sim.brightPoints, component.pointSize, _brightCss);
    _drawSpecks(context, _sim.dimPoints, component.pointSize, _dimCss);

    if (component.showScanlines) {
      context.strokeStyle = _scanlineCss.toJS;
      context.lineWidth = 1.0;
      context.beginPath();
      for (var y = 0.0; y < height; y += component.scanlineSpacing) {
        context
          ..moveTo(0.0, y)
          ..lineTo(width, y);
      }
      context.stroke();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
