// ec_birds_backdrop.dart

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

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcBirdShape, EcBirdsBoundary;

/// Custom bird drawing callback for [EcBirdsBackdrop].
///
/// The [context] is already translated to the bird's position and rotated so
/// that `+X` points along the bird's flight direction. [size] is the bird's
/// scaled radius/length in CSS pixels, [flap] oscillates in `[-1.0, 1.0]` for
/// wing animation, and [color] is the bird's resolved CSS color string.
typedef EcBirdPainter = void Function(
  web.CanvasRenderingContext2D context,
  double size,
  double flap,
  String color,
);

const Color _kDefaultColor0 = Color.rgba(
  (EcSimBirdsDefaults.color0 >> 16) & 0xFF,
  (EcSimBirdsDefaults.color0 >> 8) & 0xFF,
  EcSimBirdsDefaults.color0 & 0xFF,
  ((EcSimBirdsDefaults.color0 >> 24) & 0xFF) / 255.0,
);

const Color _kDefaultColor1 = Color.rgba(
  (EcSimBirdsDefaults.color1 >> 16) & 0xFF,
  (EcSimBirdsDefaults.color1 >> 8) & 0xFF,
  EcSimBirdsDefaults.color1 & 0xFF,
  ((EcSimBirdsDefaults.color1 >> 24) & 0xFF) / 255.0,
);

const Color _kDefaultColor2 = Color.rgba(
  (EcSimBirdsDefaults.color2 >> 16) & 0xFF,
  (EcSimBirdsDefaults.color2 >> 8) & 0xFF,
  EcSimBirdsDefaults.color2 & 0xFF,
  ((EcSimBirdsDefaults.color2 >> 24) & 0xFF) / 255.0,
);

/// Flocking birds backdrop powered by `ec_sim_dart`'s zero-allocation SoA
/// Boids simulation ([EcSimBirds]).
///
/// Renders onto an SSR-safe `<canvas>` with DPR scaling, `ResizeObserver`
/// tracking, color-batched Canvas2D paths, `pointer-events: none` passthrough,
/// and automatic `requestAnimationFrame` teardown when idle.
///
/// Set both [speed] and [flapSpeed] to `0.0` for frozen birds with no active
/// animation loop.
class const EcBirdsBackdrop({
  super.key,

  /// Number of birds in the flock. Must be positive.
  ///
  /// Flocks with more than 48 birds automatically switch to a zero-allocation
  /// spatial hash grid for neighbor queries. Defaults to `48`.
  final int birdCount = EcSimBirdsDefaults.birdCount,

  /// Color palette assigned across birds in the flock.
  ///
  /// Built-in shapes batch all birds of the same color into a single Canvas2D
  /// path per frame. If empty, nothing is painted.
  final List<Color> colors = const [
    _kDefaultColor0,
    _kDefaultColor1,
    _kDefaultColor2,
  ],

  /// Built-in animated bird silhouette used when [birdPainter] is `null`.
  ///
  /// Defaults to [EcBirdShape.silhouette].
  final EcBirdShape shape = EcSimBirdsDefaults.shape,

  /// Optional custom drawing callback that overrides [shape].
  final EcBirdPainter? birdPainter,

  /// Edge behavior when birds reach the viewport boundary.
  ///
  /// Defaults to [EcBirdsBoundary.softTurn].
  final EcBirdsBoundary boundary = EcSimBirdsDefaults.boundary,

  /// Base size (approximate half-wingspan / length in CSS pixels) of each bird
  /// before per-bird parallax scaling (`0.68x`–`1.24x`). Defaults to `10.0`.
  final double birdSize = EcSimBirdsDefaults.birdSize,

  /// Flight speed multiplier.
  ///
  /// `1.0` gives a gentle cruising speed; `0.0` freezes movement (birds still
  /// hover and flap if [flapSpeed] > `0.0`). Defaults to `1.0`.
  final double speed = EcSimBirdsDefaults.speed,

  /// Wing-flapping frequency in radians per second. Defaults to `8.0`.
  final double flapSpeed = EcSimBirdsDefaults.flapSpeed,

  /// Neighbor detection radius in CSS pixels for alignment and cohesion.
  /// Defaults to `72.0`.
  final double perceptionRadius = EcSimBirdsDefaults.perceptionRadius,

  /// Strength of the separation rule. Defaults to `1.4`.
  final double separationWeight = EcSimBirdsDefaults.separationWeight,

  /// Strength of the alignment rule. Defaults to `1.0`.
  final double alignmentWeight = EcSimBirdsDefaults.alignmentWeight,

  /// Strength of the cohesion rule. Defaults to `0.85`.
  final double cohesionWeight = EcSimBirdsDefaults.cohesionWeight,

  /// Deterministic random seed for initial positions, velocities, scale,
  /// flapping phase, and color assignment. Defaults to `7`.
  final int seed = EcSimBirdsDefaults.seed,

  /// Global opacity multiplier in `[0.0, 1.0]`. At `0.0`, rendering is skipped
  /// and the animation loop is canceled. Defaults to `1.0`.
  @override final double opacity = EcSimBirdsDefaults.opacity,

  /// Optional playback controller for imperative control. Defaults to `null`.
  @override final EcBackdropController? controller,

  /// Whether animation starts automatically on mount when [controller] has no
  /// explicit status. Defaults to `true`.
  @override final bool autoStart = true,

  /// Duration of the opacity fade-in transition. Defaults to `300 ms`.
  @override final Duration fadeInDuration = const Duration(milliseconds: 300),

  /// Duration of the opacity fade-out transition. Defaults to `300 ms`.
  @override final Duration fadeOutDuration = const Duration(milliseconds: 300),
}) extends StatefulComponent implements EcAnimatedBackdrop {
  this
    : assert(birdCount > 0, 'birdCount must be positive.'),
      assert(birdSize > 0.0, 'birdSize must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(flapSpeed >= 0.0, 'flapSpeed must be non-negative.'),
      assert(perceptionRadius > 0.0, 'perceptionRadius must be positive.'),
      assert(separationWeight >= 0.0, 'separationWeight must be non-negative.'),
      assert(alignmentWeight >= 0.0, 'alignmentWeight must be non-negative.'),
      assert(cohesionWeight >= 0.0, 'cohesionWeight must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBirdsBackdrop> createState() => _EcBirdsBackdropState();
}

class _EcBirdsBackdropState extends State<EcBirdsBackdrop>
    with EcBackdropCanvasMixin<EcBirdsBackdrop> {
  late final EcSimBirds _flock;
  List<String> _cssColors = const [];

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate =>
      component.speed > 0.0 || component.flapSpeed > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  @override
  void initState() {
    super.initState();
    _flock = EcSimBirds(
      count: component.birdCount,
      colorCount: component.colors.length,
      seed: component.seed,
    );
    _cssColors = [for (final color in component.colors) ecCssColor(color)];
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcBirdsBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.birdCount != component.birdCount ||
        oldComponent.seed != component.seed) {
      _flock.reallocate(
        count: component.birdCount,
        colorCount: component.colors.length,
        seed: component.seed,
      );
    } else if (oldComponent.colors.length != component.colors.length) {
      _flock.reassignColors(component.colors.length, component.seed);
    }
    if (oldComponent.colors != component.colors) {
      _cssColors = [for (final color in component.colors) ecCssColor(color)];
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
    _flock.ensureSize(width, height);
  }

  @override
  void onBackdropTick(double dt) {
    _flock.step(
      dt,
      boundary: component.boundary,
      birdSize: component.birdSize,
      speed: component.speed,
      flapSpeed: component.flapSpeed,
      perceptionRadius: component.perceptionRadius,
      separationWeight: component.separationWeight,
      alignmentWeight: component.alignmentWeight,
      cohesionWeight: component.cohesionWeight,
    );
  }

  @override
  void onBackdropReset() {
    _flock.reset(
      count: component.birdCount,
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
    _flock.ensureSize(width, height);

    final painter = component.birdPainter;
    if (painter != null) {
      for (var i = 0; i < _flock.count; i++) {
        final vx = _flock.vx[i];
        final vy = _flock.vy[i];
        final angle = math.atan2(vy, vx);
        final size = component.birdSize * _flock.scale[i];
        final flap = math.sin(_flock.flapPhase[i]);
        final color = _cssColors[_flock.colorIndex[i]];

        context.save();
        context.translate(_flock.x[i], _flock.y[i]);
        context.rotate(angle);
        painter(context, size, flap, color);
        context.restore();
      }
      return;
    }

    final count = _flock.count;
    final colorCount = _cssColors.length;
    for (var bucket = 0; bucket < colorCount; bucket++) {
      context.fillStyle = _cssColors[bucket].toJS;
      context.beginPath();
      var hasAny = false;
      for (var i = 0; i < count; i++) {
        if (_flock.colorIndex[i] != bucket) continue;
        hasAny = true;
        final bx = _flock.x[i];
        final by = _flock.y[i];
        final vx = _flock.vx[i];
        final vy = _flock.vy[i];
        final len = math.sqrt(vx * vx + vy * vy);
        final fx = len > 1e-6 ? vx / len : 1.0;
        final fy = len > 1e-6 ? vy / len : 0.0;
        final rx = -fy;
        final ry = fx;
        final s = component.birdSize * _flock.scale[i];
        final flap = math.sin(_flock.flapPhase[i]);

        switch (component.shape) {
          case EcBirdShape.silhouette:
            _addSilhouette(context, bx, by, fx, fy, rx, ry, s, flap);
          case EcBirdShape.swift:
            _addSwift(context, bx, by, fx, fy, rx, ry, s, flap);
          case EcBirdShape.origami:
            _addOrigami(context, bx, by, fx, fy, rx, ry, s, flap);
          case EcBirdShape.dart:
            _addDart(context, bx, by, fx, fy, rx, ry, s, flap);
        }
      }
      if (hasAny) {
        context.fill();
      }
    }
  }

  static void _addSilhouette(
    web.CanvasRenderingContext2D ctx,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.08 - 0.2 * absFlap);
    final tipX = s * (-0.16 - 0.36 * flap);
    final midX = s * (0.28 - 0.14 * flap);
    final midY = span * 0.56;

    final noseX = bx + fx * (0.58 * s);
    final noseY = by + fy * (0.58 * s);
    final rMidX = bx + fx * midX + rx * midY;
    final rMidY = by + fy * midX + ry * midY;
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rInX = bx + fx * (-0.12 * s) + rx * (0.24 * s);
    final rInY = by + fy * (-0.12 * s) + ry * (0.24 * s);
    final tailX = bx + fx * (-0.48 * s);
    final tailY = by + fy * (-0.48 * s);
    final lInX = bx + fx * (-0.12 * s) - rx * (0.24 * s);
    final lInY = by + fy * (-0.12 * s) - ry * (0.24 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lMidX = bx + fx * midX - rx * midY;
    final lMidY = by + fy * midX - ry * midY;

    ctx
      ..moveTo(noseX, noseY)
      ..quadraticCurveTo(rMidX, rMidY, rTipX, rTipY)
      ..quadraticCurveTo(rInX, rInY, tailX, tailY)
      ..quadraticCurveTo(lInX, lInY, lTipX, lTipY)
      ..quadraticCurveTo(lMidX, lMidY, noseX, noseY)
      ..closePath();
  }

  static void _addSwift(
    web.CanvasRenderingContext2D ctx,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.28 - 0.18 * absFlap);
    final tipX = s * (-0.34 - 0.3 * flap);

    final noseX = bx + fx * (0.76 * s);
    final noseY = by + fy * (0.76 * s);
    final rCtrlX = bx + fx * (0.3 * s) + rx * (span * 0.55);
    final rCtrlY = by + fy * (0.3 * s) + ry * (span * 0.55);
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rRootX = bx + fx * (-0.14 * s) + rx * (0.14 * s);
    final rRootY = by + fy * (-0.14 * s) + ry * (0.14 * s);
    final rForkX = bx + fx * (-0.78 * s) + rx * (0.22 * s);
    final rForkY = by + fy * (-0.78 * s) + ry * (0.22 * s);
    final notchX = bx + fx * (-0.42 * s);
    final notchY = by + fy * (-0.42 * s);
    final lForkX = bx + fx * (-0.78 * s) - rx * (0.22 * s);
    final lForkY = by + fy * (-0.78 * s) - ry * (0.22 * s);
    final lRootX = bx + fx * (-0.14 * s) - rx * (0.14 * s);
    final lRootY = by + fy * (-0.14 * s) - ry * (0.14 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lCtrlX = bx + fx * (0.3 * s) - rx * (span * 0.55);
    final lCtrlY = by + fy * (0.3 * s) - ry * (span * 0.55);

    ctx
      ..moveTo(noseX, noseY)
      ..quadraticCurveTo(rCtrlX, rCtrlY, rTipX, rTipY)
      ..lineTo(rRootX, rRootY)
      ..lineTo(rForkX, rForkY)
      ..lineTo(notchX, notchY)
      ..lineTo(lForkX, lForkY)
      ..lineTo(lRootX, lRootY)
      ..lineTo(lTipX, lTipY)
      ..quadraticCurveTo(lCtrlX, lCtrlY, noseX, noseY)
      ..closePath();
  }

  static void _addOrigami(
    web.CanvasRenderingContext2D ctx,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.15 - 0.24 * absFlap);
    final tipX = s * (-0.08 - 0.36 * flap);

    ctx
      ..moveTo(bx + fx * (0.86 * s), by + fy * (0.86 * s))
      ..lineTo(
        bx + fx * (0.18 * s) + rx * (0.2 * s),
        by + fy * (0.18 * s) + ry * (0.2 * s),
      )
      ..lineTo(bx + fx * tipX + rx * span, by + fy * tipX + ry * span)
      ..lineTo(
        bx + fx * (-0.34 * s) + rx * (0.24 * s),
        by + fy * (-0.34 * s) + ry * (0.24 * s),
      )
      ..lineTo(bx + fx * (-0.76 * s), by + fy * (-0.76 * s))
      ..lineTo(
        bx + fx * (-0.34 * s) - rx * (0.24 * s),
        by + fy * (-0.34 * s) - ry * (0.24 * s),
      )
      ..lineTo(bx + fx * tipX - rx * span, by + fy * tipX - ry * span)
      ..lineTo(
        bx + fx * (0.18 * s) - rx * (0.2 * s),
        by + fy * (0.18 * s) - ry * (0.2 * s),
      )
      ..closePath();
  }

  static void _addDart(
    web.CanvasRenderingContext2D ctx,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (0.68 - 0.1 * absFlap);
    final wingX = s * (-0.55 - 0.14 * flap);

    ctx
      ..moveTo(bx + fx * (0.85 * s), by + fy * (0.85 * s))
      ..lineTo(bx + fx * wingX + rx * span, by + fy * wingX + ry * span)
      ..lineTo(bx + fx * (-0.24 * s), by + fy * (-0.24 * s))
      ..lineTo(bx + fx * wingX - rx * span, by + fy * wingX - ry * span)
      ..closePath();
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
