// ec_game_of_life_backdrop.dart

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

const Color _kDefaultGolAlive = Color.rgba(
  (EcSimGameOfLifeDefaults.aliveColor >> 16) & 0xFF,
  (EcSimGameOfLifeDefaults.aliveColor >> 8) & 0xFF,
  EcSimGameOfLifeDefaults.aliveColor & 0xFF,
  ((EcSimGameOfLifeDefaults.aliveColor >> 24) & 0xFF) / 255.0,
);
const Color _kDefaultGolTrail = Color.rgba(
  (EcSimGameOfLifeDefaults.trailColor >> 16) & 0xFF,
  (EcSimGameOfLifeDefaults.trailColor >> 8) & 0xFF,
  EcSimGameOfLifeDefaults.trailColor & 0xFF,
  ((EcSimGameOfLifeDefaults.trailColor >> 24) & 0xFF) / 255.0,
);

/// Conway's Game of Life cellular automaton backdrop with smooth fade trails.
class const EcGameOfLifeBackdrop({
  super.key,

  /// Width and height of each square cell in CSS pixels. Must be `>= 4.0`.
  /// Defaults to `14.0`.
  final double cellSize = EcSimGameOfLifeDefaults.cellSize,

  /// Color of currently living cells.
  final Color aliveColor = _kDefaultGolAlive,

  /// Color of recently vacated cells as their fade trail decays.
  final Color trailColor = _kDefaultGolTrail,

  /// Initial fraction of living cells in `(0.0, 1.0)`. Defaults to `0.22`.
  final double density = EcSimGameOfLifeDefaults.density,

  /// Number of cellular automaton generations per second. Set to `0.0` to freeze.
  final double stepRate = EcSimGameOfLifeDefaults.stepRate,

  /// Gap inset on each side of a cell in CSS pixels. Defaults to `1.5`.
  final double cellPadding = EcSimGameOfLifeDefaults.cellPadding,

  /// Corner radius of each cell tile in CSS pixels. Defaults to `2.5`.
  final double borderRadius = EcSimGameOfLifeDefaults.borderRadius,

  /// Deterministic random seed. Defaults to `61`.
  final int seed = EcSimGameOfLifeDefaults.seed,

  /// Whether to auto-launch gliders when the board dies out or stagnates.
  final bool autoReseed = EcSimGameOfLifeDefaults.autoReseed,

  /// Global opacity multiplier in `[0.0, 1.0]`. Defaults to `1.0`.
  @override final double opacity = EcSimGameOfLifeDefaults.opacity,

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
    : assert(cellSize >= 4.0, 'cellSize must be at least 4.0.'),
      assert(
        density > 0.0 && density < 1.0,
        'density must be between 0.0 and 1.0.',
      ),
      assert(stepRate >= 0.0, 'stepRate must be non-negative.'),
      assert(cellPadding >= 0.0, 'cellPadding must be non-negative.'),
      assert(borderRadius >= 0.0, 'borderRadius must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcGameOfLifeBackdrop> createState() => _EcGameOfLifeBackdropState();
}

class _EcGameOfLifeBackdropState extends State<EcGameOfLifeBackdrop>
    with EcBackdropCanvasMixin<EcGameOfLifeBackdrop> {
  static const int _fadeBuckets = 4;

  late final EcSimGameOfLife _sim;
  late List<String> _aliveColors;
  late List<String> _trailColors;

  @override
  EcBackdropController? get backdropController => component.controller;

  @override
  bool get backdropAutoStart => component.autoStart;

  @override
  bool get backdropHasActiveRate => component.stepRate > 0.0;

  @override
  double get backdropOpacity => component.opacity;

  @override
  Duration get backdropFadeInDuration => component.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => component.fadeOutDuration;

  void _rebuildColors() {
    final alive = ecParseColor(component.aliveColor);
    final trail = ecParseColor(component.trailColor);
    _aliveColors = List<String>.generate(_fadeBuckets, (bucket) {
      if (bucket == _fadeBuckets - 1) return alive.toCss();
      return alive.toCss((bucket + 0.5) / _fadeBuckets);
    }, growable: false);
    _trailColors = List<String>.generate(
      _fadeBuckets,
      (bucket) => trail.toCss((bucket + 0.5) / _fadeBuckets),
      growable: false,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimGameOfLife(
      density: component.density,
      seed: component.seed,
      autoReseed: component.autoReseed,
    );
    _rebuildColors();
    initBackdropPlayback();
  }

  @override
  void didUpdateComponent(covariant EcGameOfLifeBackdrop oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.autoReseed != component.autoReseed) {
      _sim.autoReseed = component.autoReseed;
    }
    if (oldComponent.cellSize != component.cellSize ||
        oldComponent.density != component.density ||
        oldComponent.seed != component.seed) {
      _sim.reset(density: component.density, seed: component.seed);
    }
    if (oldComponent.aliveColor != component.aliveColor ||
        oldComponent.trailColor != component.trailColor) {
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
  void onBackdropResize(double width, double height) {
    _sim.ensureGrid(width, height, component.cellSize);
  }

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, stepRate: component.stepRate);
  }

  @override
  void onBackdropReset() {
    _sim.reset(density: component.density, seed: component.seed);
  }

  static void _addRoundedRect(
    web.CanvasRenderingContext2D ctx,
    double l,
    double t,
    double r,
    double b,
    double rad,
  ) {
    ctx
      ..moveTo(l + rad, t)
      ..lineTo(r - rad, t)
      ..quadraticCurveTo(r, t, r, t + rad)
      ..lineTo(r, b - rad)
      ..quadraticCurveTo(r, b, r - rad, b)
      ..lineTo(l + rad, b)
      ..quadraticCurveTo(l, b, l, b - rad)
      ..lineTo(l, t + rad)
      ..quadraticCurveTo(l, t, l + rad, t)
      ..closePath();
  }

  void _paintBucket(
    web.CanvasRenderingContext2D ctx,
    int bucket, {
    required bool alive,
    required double cellSize,
    required double padding,
    required double tileExtent,
    required double rad,
  }) {
    final cols = _sim.cols;
    final rows = _sim.rows;
    final curr = _sim.curr;
    final fade = _sim.fade;
    final hasRadius = rad > 0.0;
    final flag = alive ? 1 : 0;

    ctx.beginPath();
    var hasAny = false;
    for (var y = 0; y < rows; y++) {
      final top = y * cellSize + padding;
      final rowOffset = y * cols;
      for (var x = 0; x < cols; x++) {
        final idx = rowOffset + x;
        if (curr[idx] != flag) continue;
        final f = fade[idx];
        if (f <= 0.01) continue;
        final b = (f * _fadeBuckets).floor().clamp(0, _fadeBuckets - 1);
        if (b != bucket) continue;
        hasAny = true;
        final left = x * cellSize + padding;
        if (hasRadius) {
          _addRoundedRect(
            ctx,
            left,
            top,
            left + tileExtent,
            top + tileExtent,
            rad,
          );
        } else {
          ctx.rect(left, top, tileExtent, tileExtent);
        }
      }
    }
    if (hasAny) {
      ctx.fillStyle =
          (alive ? _aliveColors[bucket] : _trailColors[bucket]).toJS;
      ctx.fill();
    }
  }

  @override
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  ) {
    final cellSize = component.cellSize;
    _sim.ensureGrid(width, height, cellSize);
    final padding = component.cellPadding;
    final tileExtent = math.max(1.0, cellSize - padding * 2.0);
    final rad = math.min(component.borderRadius, tileExtent * 0.5);

    for (var b = 0; b < _fadeBuckets; b++) {
      _paintBucket(
        context,
        b,
        alive: false,
        cellSize: cellSize,
        padding: padding,
        tileExtent: tileExtent,
        rad: rad,
      );
    }
    for (var b = 0; b < _fadeBuckets; b++) {
      _paintBucket(
        context,
        b,
        alive: true,
        cellSize: cellSize,
        padding: padding,
        tileExtent: tileExtent,
        rad: rad,
      );
    }
  }

  @override
  Component build(BuildContext context) => buildBackdropCanvas();
}
