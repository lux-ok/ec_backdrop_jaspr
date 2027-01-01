// ec_wave_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultWave0 = Color.rgba(
  (EcSimWaveDefaults.color0 >> 16) & 0xFF,
  (EcSimWaveDefaults.color0 >> 8) & 0xFF,
  EcSimWaveDefaults.color0 & 0xFF,
  ((EcSimWaveDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultWave1 = Color.rgba(
  (EcSimWaveDefaults.color1 >> 16) & 0xFF,
  (EcSimWaveDefaults.color1 >> 8) & 0xFF,
  EcSimWaveDefaults.color1 & 0xFF,
  ((EcSimWaveDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultWave2 = Color.rgba(
  (EcSimWaveDefaults.color2 >> 16) & 0xFF,
  (EcSimWaveDefaults.color2 >> 8) & 0xFF,
  EcSimWaveDefaults.color2 & 0xFF,
  ((EcSimWaveDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Layered translucent fluid sine-wave backdrop rendered with cached vertical
/// gradients on an SSR-safe `<canvas>`.
class const EcWaveBackdrop({
  super.key,

  /// Color palette for the layered waves from back to front.
  final List<Color> colors = const [
    _kDefaultWave0,
    _kDefaultWave1,
    _kDefaultWave2,
  ],

  /// Horizontal wave phase speed multiplier. Set to `0.0` for static waves.
  final double speed = EcSimWaveDefaults.speed,

  /// Vertical crest amplitude in CSS pixels. Defaults to `26.0`.
  final double amplitude = EcSimWaveDefaults.amplitude,

  /// Vertical height occupied by the wave baseline as a fraction of height.
  /// Defaults to `0.45`.
  final double heightFactor = EcSimWaveDefaults.heightFactor,

  /// Number of primary wave cycles spanning the viewport width.
  /// Defaults to `1.5`.
  final double frequency = EcSimWaveDefaults.frequency,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimWaveDefaults.opacity,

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
    : assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(amplitude >= 0.0, 'amplitude must be non-negative.'),
      assert(
        heightFactor >= 0.0 && heightFactor <= 1.0,
        'heightFactor must be between 0.0 and 1.0.',
      ),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcWaveBackdrop> createState() => _EcWaveBackdropState();
}

class _EcWaveBackdropState extends State<EcWaveBackdrop>
    with EcBackdropCanvasMixin<EcWaveBackdrop> {
  final EcSimWave _sim = EcSimWave();
  List<EcRgba> _rgbaColors = const [];
  List<web.CanvasGradient>? _gradients;
  web.CanvasRenderingContext2D? _gradientCtx;
  double _cachedWidth = 0.0;
  double _cachedHeight = 0.0;
  double _cachedAmplitude = -1.0;
  double _cachedHeightFactor = -1.0;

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
    _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcWaveBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.colors != component.colors) {
      _rgbaColors = [for (final c in component.colors) ecParseColor(c)];
      _gradients = null;
    }
    if (oldComponent.amplitude != component.amplitude ||
        oldComponent.heightFactor != component.heightFactor) {
      _gradients = null;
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
    _gradients = null;
  }

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset();
  }

  void _ensureGradients(
    web.CanvasRenderingContext2D ctx,
    double width,
    double height,
  ) {
    if (_gradients != null &&
        identical(_gradientCtx, ctx) &&
        _cachedWidth == width &&
        _cachedHeight == height &&
        _cachedAmplitude == component.amplitude &&
        _cachedHeightFactor == component.heightFactor) {
      return;
    }
    _gradientCtx = ctx;
    _cachedWidth = width;
    _cachedHeight = height;
    _cachedAmplitude = component.amplitude;
    _cachedHeightFactor = component.heightFactor;

    final count = _rgbaColors.length;
    _gradients = List<web.CanvasGradient>.generate(count, (layer) {
      final layerY = EcSimWave.layerBaselineY(
        height: height,
        heightFactor: component.heightFactor,
        amplitude: component.amplitude,
        layerIndex: layer,
        layerCount: count,
      );
      final layerAmp = EcSimWave.layerAmplitude(
        amplitude: component.amplitude,
        layerIndex: layer,
        layerCount: count,
      );
      final topY = layerY - layerAmp;
      final c = _rgbaColors[layer];
      final grad = ctx.createLinearGradient(0.0, topY, 0.0, topY + height);
      grad.addColorStop(0.0, c.toCss());
      grad.addColorStop(1.0, c.toCss(0.25));
      return grad;
    }, growable: false);
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    if (_rgbaColors.isEmpty) return;
    _ensureGradients(context, width, height);

    _sim.computeFrame(
      width: width,
      height: height,
      layerCount: _rgbaColors.length,
      amplitude: component.amplitude,
      heightFactor: component.heightFactor,
      frequency: component.frequency,
    );

    final count = _sim.layerCount;
    final samples = _sim.sampleCount;
    final wx = _sim.waveX;
    final wy = _sim.waveY;
    final gradients = _gradients!;

    for (var i = 0; i < count; i++) {
      final base = i * samples;
      context.beginPath();
      context.moveTo(0.0, height);
      for (var s = 0; s < samples; s++) {
        context.lineTo(wx[base + s], wy[base + s]);
      }
      context.lineTo(width, height);
      context.closePath();

      context.fillStyle = gradients[i];
      context.fill();
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
