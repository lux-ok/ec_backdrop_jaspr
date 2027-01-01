// ec_warp_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop.dart';
import 'ec_backdrop_canvas.dart';
import 'ec_backdrop_color.dart';
import 'ec_backdrop_controller.dart';

const Color _kDefaultWarp0 = Color.rgba(
  (EcSimWarpDefaults.color0 >> 16) & 0xFF,
  (EcSimWarpDefaults.color0 >> 8) & 0xFF,
  EcSimWarpDefaults.color0 & 0xFF,
  ((EcSimWarpDefaults.color0 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultWarp1 = Color.rgba(
  (EcSimWarpDefaults.color1 >> 16) & 0xFF,
  (EcSimWarpDefaults.color1 >> 8) & 0xFF,
  EcSimWarpDefaults.color1 & 0xFF,
  ((EcSimWarpDefaults.color1 >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultWarp2 = Color.rgba(
  (EcSimWarpDefaults.color2 >> 16) & 0xFF,
  (EcSimWarpDefaults.color2 >> 8) & 0xFF,
  EcSimWarpDefaults.color2 & 0xFF,
  ((EcSimWarpDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// 3D perspective hyperspace warp-speed star-streak tunnel backdrop.
class const EcWarpBackdrop({
  super.key,

  /// Number of 3D warp stars. Must be positive. Defaults to `110`.
  final int starCount = EcSimWarpDefaults.starCount,

  /// Color palette assigned across star streaks.
  final List<Color> colors = const [
    _kDefaultWarp0,
    _kDefaultWarp1,
    _kDefaultWarp2,
  ],

  /// Forward travel speed multiplier. Set to `0.0` for frozen streaks.
  final double speed = EcSimWarpDefaults.speed,

  /// Multiplier controlling the radial tail length of each star streak.
  final double streakLength = EcSimWarpDefaults.streakLength,

  /// Stroke width of star streaks in CSS pixels. Defaults to `1.5`.
  final double strokeWidth = EcSimWarpDefaults.strokeWidth,

  /// Deterministic random seed. Defaults to `131`.
  final int seed = EcSimWarpDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimWarpDefaults.opacity,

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
    : assert(starCount > 0, 'starCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(streakLength > 0.0, 'streakLength must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcWarpBackdrop> createState() => _EcWarpBackdropState();
}

class _EcWarpBackdropState extends State<EcWarpBackdrop>
    with EcBackdropCanvasMixin<EcWarpBackdrop> {
  late final EcSimWarp _sim;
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
    _sim = EcSimWarp(
      count: component.starCount,
      colorCount: component.colors.length,
      seed: component.seed,
    );
    _cssColors = [for (final c in component.colors) ecCssColor(c)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcWarpBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.starCount != component.starCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(
        count: component.starCount,
        colorCount: component.colors.length,
        seed: component.seed,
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
  void onBackdropResize(double width, double height) {}

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: component.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: component.starCount,
      colorCount: component.colors.length,
      seed: component.seed,
    );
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
      streakLength: component.streakLength,
    );

    final n = _sim.count;
    final headX = _sim.headX;
    final headY = _sim.headY;
    final tailX = _sim.tailX;
    final tailY = _sim.tailY;
    final visible = _sim.visible;
    final colorIndex = _sim.colorIndex;
    final cLen = _cssColors.length;

    context.lineWidth = component.strokeWidth;
    context.lineCap = 'round';

    for (var c = 0; c < cLen; c++) {
      context.beginPath();
      var hasAny = false;
      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % cLen != c || visible[i] == 0) continue;
        hasAny = true;
        context
          ..moveTo(tailX[i], tailY[i])
          ..lineTo(headX[i], headY[i]);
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
