// ec_starfield_backdrop.dart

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

const Color _kDefaultStarfieldColor = Color.rgba(
  (EcSimStarfieldDefaults.color >> 16) & 0xFF,
  (EcSimStarfieldDefaults.color >> 8) & 0xFF,
  EcSimStarfieldDefaults.color & 0xFF,
  ((EcSimStarfieldDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Drifting twinkling starfield backdrop with subtle starlight cross-glints.
class const EcStarfieldBackdrop({
  super.key,

  /// Number of stars rendered across the viewport. Must be positive.
  /// Defaults to `90`.
  final int starCount = EcSimStarfieldDefaults.starCount,

  /// Base starlight color.
  final Color color = _kDefaultStarfieldColor,

  /// Parallax drift speed multiplier. Defaults to `0.35`.
  final double speed = EcSimStarfieldDefaults.speed,

  /// Twinkle modulation speed multiplier. Defaults to `1.4`.
  final double twinkleSpeed = EcSimStarfieldDefaults.twinkleSpeed,

  /// Maximum radius of foreground stars in CSS pixels. Defaults to `2.0`.
  final double maxRadius = EcSimStarfieldDefaults.maxRadius,

  /// Whether bright foreground stars emit subtle cross-glint rays.
  final bool showGlint = EcSimStarfieldDefaults.showGlint,

  /// Deterministic random seed. Defaults to `42`.
  final int seed = EcSimStarfieldDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimStarfieldDefaults.opacity,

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
      assert(twinkleSpeed >= 0.0, 'twinkleSpeed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcStarfieldBackdrop> createState() => _EcStarfieldBackdropState();
}

class _EcStarfieldBackdropState extends State<EcStarfieldBackdrop>
    with EcBackdropCanvasMixin<EcStarfieldBackdrop> {
  late final EcSimStarfield _sim;
  late EcRgba _rgbaColor;
  late List<String> _glintColors;

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate =>
      component.speed > 0.0 || component.twinkleSpeed > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  void _rebuildColors() {
    _rgbaColor = ecParseColor(component.color);
    _glintColors = List<String>.generate(EcSimStarfield.glintBucketCount, (
      bucket,
    ) {
      final repTwinkle =
          0.72 + ((bucket + 0.5) / EcSimStarfield.glintBucketCount) * 0.28;
      return _rgbaColor.toCss(0.91 * repTwinkle * 0.65);
    }, growable: false);
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimStarfield(count: component.starCount, seed: component.seed);
    _rebuildColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcStarfieldBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.starCount != component.starCount ||
        oldComponent.seed != component.seed) {
      _sim.reallocate(count: component.starCount, seed: component.seed);
    }
    if (oldComponent.color != component.color) {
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
    _sim.step(dt);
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
      speed: component.speed,
      twinkleSpeed: component.twinkleSpeed,
      maxRadius: component.maxRadius,
      showGlint: component.showGlint,
    );

    final n = _sim.count;
    final sx = _sim.starX;
    final sy = _sim.starY;
    final sr = _sim.starRadius;
    final sa = _sim.starAlphaFactor;
    final arm = _sim.starGlintArm;
    final gb = _sim.starGlintBucket;

    for (var i = 0; i < n; i++) {
      context.fillStyle = _rgbaColor.toCss(sa[i]).toJS;
      context.beginPath();
      context.arc(sx[i], sy[i], sr[i], 0.0, math.pi * 2.0);
      context.fill();
    }

    if (component.showGlint) {
      context.lineWidth = 0.8;
      context.lineCap = 'round';
      for (var b = 0; b < EcSimStarfield.glintBucketCount; b++) {
        context.beginPath();
        var hasAny = false;
        for (var i = 0; i < n; i++) {
          if (gb[i] != b) continue;
          hasAny = true;
          final px = sx[i];
          final py = sy[i];
          final a = arm[i];
          context
            ..moveTo(px - a, py)
            ..lineTo(px + a, py)
            ..moveTo(px, py - a)
            ..lineTo(px, py + a);
        }
        if (hasAny) {
          context.strokeStyle = _glintColors[b].toJS;
          context.stroke();
        }
      }
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
