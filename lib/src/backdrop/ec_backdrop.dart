// ec_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_aurora_backdrop.dart';
import 'ec_backdrop_controller.dart';
import 'ec_birds_backdrop.dart';
import 'ec_blur_backdrop.dart';
import 'ec_bokeh_backdrop.dart';
import 'ec_caustics_backdrop.dart';
import 'ec_dna_helix_backdrop.dart';
import 'ec_fireflies_backdrop.dart';
import 'ec_flow_field_backdrop.dart';
import 'ec_game_of_life_backdrop.dart';
import 'ec_grid_backdrop.dart';
import 'ec_halftone_backdrop.dart';
import 'ec_lightning_backdrop.dart';
import 'ec_lissajous_backdrop.dart';
import 'ec_low_poly_backdrop.dart';
import 'ec_matrix_rain_backdrop.dart';
import 'ec_metaballs_backdrop.dart';
import 'ec_petals_backdrop.dart';
import 'ec_plexus_backdrop.dart';
import 'ec_radar_backdrop.dart';
import 'ec_rain_backdrop.dart';
import 'ec_ripple_backdrop.dart';
import 'ec_snow_backdrop.dart';
import 'ec_starfield_backdrop.dart';
import 'ec_topographic_backdrop.dart';
import 'ec_tv_noise_backdrop.dart';
import 'ec_vignette_backdrop.dart';
import 'ec_warp_backdrop.dart';
import 'ec_wave_backdrop.dart';

/// Decorative backdrop components usable in `EcBackdropBox`,
/// `EcBackdropLayer`, positioned HTML elements, or standalone.
abstract interface class EcBackdrop implements Component {
  /// Global opacity / intensity multiplier in `[0.0, 1.0]`.
  ///
  /// At `0.0`, rendering is skipped completely and animated backdrops cancel
  /// their `requestAnimationFrame` loop for zero idle CPU cost.
  double get opacity;

  /// Soft drifting aurora / ambient mesh-glow backdrop.
  const factory EcBackdrop.aurora({
    Key? key,
    List<Color> colors,
    double opacity,
    double speed,
    double blurSigma,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcAuroraBackdrop;

  /// Flocking birds backdrop powered by a zero-allocation SoA Boids simulation.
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

  /// Frosted glass blur backdrop powered by CSS `backdrop-filter: blur(...)`.
  const factory EcBackdrop.blur({
    Key? key,
    double sigmaX,
    double? sigmaY,
    Color? color,
    double opacity,
  }) = EcBlurBackdrop;

  /// Shallow depth-of-field lens bokeh backdrop with soft-rim discs or hexagons.
  const factory EcBackdrop.bokeh({
    Key? key,
    int count,
    List<Color> colors,
    EcBokehShape shape,
    double minRadius,
    double maxRadius,
    double speed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcBokehBackdrop;

  /// Shimmering underwater Voronoi caustics light-web backdrop.
  const factory EcBackdrop.caustics({
    Key? key,
    int cellCount,
    Color color,
    Color highlightColor,
    double resolution,
    double speed,
    double intensity,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcCausticsBackdrop;

  /// 3D projected rotating DNA double-helix particle ribbon backdrop.
  const factory EcBackdrop.dnaHelix({
    Key? key,
    Color strandColorA,
    Color strandColorB,
    Color rungColor,
    int pairCount,
    double turns,
    double amplitude,
    double nodeRadius,
    double speed,
    EcSimAxis axis,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcDnaHelixBackdrop;

  /// Bioluminescent fireflies backdrop with Brownian drift and breathing halos.
  const factory EcBackdrop.fireflies({
    Key? key,
    int count,
    List<Color> colors,
    double maxRadius,
    double glowScale,
    double speed,
    double pulseSpeed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcFirefliesBackdrop;

  /// Flowing silk-ribbon particle backdrop driven by a 2D smooth-noise field.
  const factory EcBackdrop.flowField({
    Key? key,
    int particleCount,
    int trailLength,
    List<Color> colors,
    double strokeWidth,
    double speed,
    double noiseScale,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcFlowFieldBackdrop;

  /// Conway's Game of Life cellular automaton backdrop with smooth fade trails.
  const factory EcBackdrop.gameOfLife({
    Key? key,
    double cellSize,
    Color aliveColor,
    Color trailColor,
    double density,
    double stepRate,
    double cellPadding,
    double borderRadius,
    int seed,
    bool autoReseed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcGameOfLifeBackdrop;

  /// Static geometric dot-matrix, hairline grid, or crosshair backdrop.
  const factory EcBackdrop.grid({
    Key? key,
    EcGridPattern pattern,
    double spacing,
    Color color,
    double opacity,
    double strokeWidth,
    double dotRadius,
    double crossSize,
  }) = EcGridBackdrop;

  /// Dynamic halftone dot-matrix backdrop pulsing across a 2D wave field.
  const factory EcBackdrop.halftone({
    Key? key,
    double spacing,
    double minRadius,
    double maxRadius,
    Color color,
    Color secondaryColor,
    double speed,
    double frequency,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcHalftoneBackdrop;

  /// Fractal lightning / plasma-arc backdrop generated via midpoint displacement.
  const factory EcBackdrop.lightning({
    Key? key,
    Color color,
    Color coreColor,
    int boltCount,
    double frequency,
    double strokeWidth,
    double speed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLightningBackdrop;

  /// Mathematical Lissajous / Harmonograph glowing silk-ribbon backdrop.
  const factory EcBackdrop.lissajous({
    Key? key,
    List<Color> colors,
    int ribbonCount,
    double freqX,
    double freqY,
    double strokeWidth,
    double speed,
    int samples,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLissajousBackdrop;

  /// Animated low-poly faceted triangular mesh backdrop.
  const factory EcBackdrop.lowPoly({
    Key? key,
    List<Color> colors,
    double cellSize,
    double jitter,
    double speed,
    double lightIntensity,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLowPolyBackdrop;

  /// Cyberpunk glowing digital rain-streaks backdrop.
  const factory EcBackdrop.matrixRain({
    Key? key,
    Color color,
    double opacity,
    int columnCount,
    double speed,
    double strokeWidth,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcMatrixRainBackdrop;

  /// Organic liquid-glass / lava-lamp metaballs backdrop.
  const factory EcBackdrop.metaballs({
    Key? key,
    int ballCount,
    List<Color> colors,
    double minRadius,
    double maxRadius,
    double resolution,
    double threshold,
    bool filled,
    double strokeWidth,
    double speed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcMetaballsBackdrop;

  /// 3D tumbling falling petals / leaves backdrop with wind gusts.
  const factory EcBackdrop.petals({
    Key? key,
    int petalCount,
    List<Color> colors,
    EcPetalShape shape,
    double petalSize,
    double speed,
    double wind,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcPetalsBackdrop;

  /// Drifting constellation / plexus network backdrop with proximity-faded edges.
  const factory EcBackdrop.plexus({
    Key? key,
    int nodeCount,
    double maxDistance,
    Color nodeColor,
    Color lineColor,
    double nodeRadius,
    double strokeWidth,
    double speed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcPlexusBackdrop;

  /// Rotating radar sweep backdrop with concentric rings and phosphor blips.
  const factory EcBackdrop.radar({
    Key? key,
    Color color,
    int ringCount,
    int blipCount,
    double sweepAngle,
    double speed,
    bool showCrosshair,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRadarBackdrop;

  /// Slanted parallax rainfall backdrop with ground-impact splash ripples.
  const factory EcBackdrop.rain({
    Key? key,
    int dropCount,
    Color color,
    Color splashColor,
    double speed,
    double angle,
    double strokeWidth,
    bool showSplashes,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRainBackdrop;

  /// Expanding concentric sonar / water-ripple backdrop.
  const factory EcBackdrop.ripple({
    Key? key,
    Color color,
    EcSimAlignment center,
    int ringCount,
    double strokeWidth,
    double speed,
    bool fill,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRippleBackdrop;

  /// Gently falling parallax snowflakes backdrop.
  const factory EcBackdrop.snow({
    Key? key,
    int flakeCount,
    Color color,
    double speed,
    double wind,
    double maxRadius,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcSnowBackdrop;

  /// Drifting twinkling starfield backdrop with subtle starlight glints.
  const factory EcBackdrop.starfield({
    Key? key,
    int starCount,
    Color color,
    double speed,
    double twinkleSpeed,
    double maxRadius,
    bool showGlint,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcStarfieldBackdrop;

  /// Animated topographic map contour-lines backdrop.
  const factory EcBackdrop.topographic({
    Key? key,
    Color color,
    Color indexColor,
    int levelCount,
    double resolution,
    double noiseScale,
    double strokeWidth,
    double speed,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcTopographicBackdrop;

  /// Vintage CRT television static noise and scanline backdrop.
  const factory EcBackdrop.tvNoise({
    Key? key,
    double fps,
    double density,
    double pointSize,
    Color brightColor,
    Color dimColor,
    Color scanlineColor,
    double scanlineSpacing,
    bool showScanlines,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcTvNoiseBackdrop;

  /// Radial vignette backdrop that darkens or tints outer edges.
  const factory EcBackdrop.vignette({
    Key? key,
    Color color,
    double opacity,
    EcSimAlignment center,
    double radius,
    double innerStop,
    double outerStop,
  }) = EcVignetteBackdrop;

  /// 3D perspective hyperspace warp-speed star-streak tunnel backdrop.
  const factory EcBackdrop.warp({
    Key? key,
    int starCount,
    List<Color> colors,
    double speed,
    double streakLength,
    double strokeWidth,
    int seed,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcWarpBackdrop;

  /// Layered translucent fluid sine-wave backdrop.
  const factory EcBackdrop.wave({
    Key? key,
    List<Color> colors,
    double speed,
    double amplitude,
    double heightFactor,
    double frequency,
    double opacity,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcWaveBackdrop;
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
