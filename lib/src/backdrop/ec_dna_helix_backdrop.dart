// ec_dna_helix_backdrop.dart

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

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcSimAxis;

const Color _kDefaultStrandA = Color.rgba(
  (EcSimDnaHelixDefaults.strandColorA >> 16) & 0xFF,
  (EcSimDnaHelixDefaults.strandColorA >> 8) & 0xFF,
  EcSimDnaHelixDefaults.strandColorA & 0xFF,
  ((EcSimDnaHelixDefaults.strandColorA >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultStrandB = Color.rgba(
  (EcSimDnaHelixDefaults.strandColorB >> 16) & 0xFF,
  (EcSimDnaHelixDefaults.strandColorB >> 8) & 0xFF,
  EcSimDnaHelixDefaults.strandColorB & 0xFF,
  ((EcSimDnaHelixDefaults.strandColorB >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultRung = Color.rgba(
  (EcSimDnaHelixDefaults.rungColor >> 16) & 0xFF,
  (EcSimDnaHelixDefaults.rungColor >> 8) & 0xFF,
  EcSimDnaHelixDefaults.rungColor & 0xFF,
  ((EcSimDnaHelixDefaults.rungColor >> 24) & 0xFF) / 255.0,
);

/// 3D projected rotating DNA double-helix particle ribbon backdrop.
class const EcDnaHelixBackdrop({
  super.key,

  /// Color of the first helix strand nodes.
  final Color strandColorA = _kDefaultStrandA,

  /// Color of the second counter-phase helix strand nodes.
  final Color strandColorB = _kDefaultStrandB,

  /// Color of the connecting base-pair rungs.
  final Color rungColor = _kDefaultRung,

  /// Number of base-pair rungs along the helix. Must be `>= 4`.
  /// Defaults to `22`.
  final int pairCount = EcSimDnaHelixDefaults.pairCount,

  /// Number of full 360-degree twists across the viewport. Defaults to `2.2`.
  final double turns = EcSimDnaHelixDefaults.turns,

  /// Helix half-width relative to cross-axis viewport size in `(0.0, 0.5]`.
  final double amplitude = EcSimDnaHelixDefaults.amplitude,

  /// Base radius of each strand node in CSS pixels. Defaults to `4.2`.
  final double nodeRadius = EcSimDnaHelixDefaults.nodeRadius,

  /// Rotation speed in radians per second. Set to `0.0` for a static helix.
  final double speed = EcSimDnaHelixDefaults.speed,

  /// Primary axis along which the helix spans. Defaults to [EcSimAxis.vertical].
  final EcSimAxis axis = EcSimAxis.vertical,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimDnaHelixDefaults.opacity,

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
    : assert(pairCount >= 4, 'pairCount must be at least 4.'),
      assert(turns > 0.0, 'turns must be positive.'),
      assert(
        amplitude > 0.0 && amplitude <= 0.5,
        'amplitude must be in (0.0, 0.5].',
      ),
      assert(nodeRadius > 0.0, 'nodeRadius must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcDnaHelixBackdrop> createState() => _EcDnaHelixBackdropState();
}

class _EcDnaHelixBackdropState extends State<EcDnaHelixBackdrop>
    with EcBackdropCanvasMixin<EcDnaHelixBackdrop> {
  final EcSimDnaHelix _sim = EcSimDnaHelix();
  late EcRgba _rgbaA;
  late EcRgba _rgbaB;
  late EcRgba _rgbaRung;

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
    _rgbaA = ecParseColor(component.strandColorA);
    _rgbaB = ecParseColor(component.strandColorB);
    _rgbaRung = ecParseColor(component.rungColor);
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcDnaHelixBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.strandColorA != component.strandColorA) {
      _rgbaA = ecParseColor(component.strandColorA);
    }
    if (oldComponent.strandColorB != component.strandColorB) {
      _rgbaB = ecParseColor(component.strandColorB);
    }
    if (oldComponent.rungColor != component.rungColor) {
      _rgbaRung = ecParseColor(component.rungColor);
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
      pairCount: component.pairCount,
      turns: component.turns,
      amplitude: component.amplitude,
      nodeRadius: component.nodeRadius,
      axis: component.axis,
    );

    context.lineWidth = _sim.rungStrokeWidth;
    context.lineCap = 'round';

    final n = _sim.pairCount;
    final ax = _sim.ax;
    final ay = _sim.ay;
    final bx = _sim.bx;
    final by = _sim.by;
    final depthA = _sim.depthA;
    final depthB = _sim.depthB;
    final radA = _sim.radA;
    final radB = _sim.radB;
    final alphaA = _sim.alphaFactorA;
    final alphaB = _sim.alphaFactorB;
    final rungAlpha = _sim.rungAlphaFactor;

    for (var i = 0; i < n; i++) {
      context.strokeStyle = _rgbaRung.toCss(rungAlpha[i]).toJS;
      context.beginPath();
      context
        ..moveTo(ax[i], ay[i])
        ..lineTo(bx[i], by[i]);
      context.stroke();

      final colA = _rgbaA.toCss(alphaA[i]).toJS;
      final colB = _rgbaB.toCss(alphaB[i]).toJS;
      if (depthA[i] < depthB[i]) {
        context.fillStyle = colA;
        context.beginPath();
        context.arc(ax[i], ay[i], radA[i], 0.0, math.pi * 2.0);
        context.fill();

        context.fillStyle = colB;
        context.beginPath();
        context.arc(bx[i], by[i], radB[i], 0.0, math.pi * 2.0);
        context.fill();
      } else {
        context.fillStyle = colB;
        context.beginPath();
        context.arc(bx[i], by[i], radB[i], 0.0, math.pi * 2.0);
        context.fill();

        context.fillStyle = colA;
        context.beginPath();
        context.arc(ax[i], ay[i], radA[i], 0.0, math.pi * 2.0);
        context.fill();
      }
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
