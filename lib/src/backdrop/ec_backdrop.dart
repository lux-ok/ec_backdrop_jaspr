// ec_backdrop.dart

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_backdrop_controller.dart';
import 'ec_birds_backdrop.dart';

/// Decorative backdrop components usable inside positioned containers.
abstract interface class EcBackdrop implements Component {
  /// Global opacity / intensity multiplier in `[0.0, 1.0]`.
  ///
  /// At `0.0`, rendering is skipped completely and animated backdrops cancel
  /// their `requestAnimationFrame` loop for zero idle CPU cost.
  double get opacity;

  /// Creates a flocking birds backdrop powered by a zero-allocation SoA Boids
  /// simulation from `ec_sim_dart`.
  const factory EcBackdrop.birds({
    Key? key,
    int birdCount,
    List<Color> colors,
    EcBirdShape shape,
    EcBirdPainter? birdPainter,
    EcBirdsBoundary boundary,
    double birdSize,
    double speed,
    double flapSpeed,
    double perceptionRadius,
    double separationWeight,
    double alignmentWeight,
    double cohesionWeight,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcBirdsBackdrop;
}

/// Animated backdrop contract extending [EcBackdrop] with unified playback and
/// opacity fade controls.
abstract interface class EcAnimatedBackdrop implements EcBackdrop {
  /// Optional imperative playback controller.
  EcBackdropController? get controller;

  /// Whether playback starts automatically on mount when [controller] has no
  /// explicit status.
  bool get autoStart;

  /// Opacity fade-in duration when transitioning from stopped to visible.
  Duration get fadeInDuration;

  /// Opacity fade-out duration when transitioning from visible to stopped.
  Duration get fadeOutDuration;
}
