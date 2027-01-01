// ec_backdrop_jaspr.dart

/// High-performance, zero-allocation procedural animated backdrops for Jaspr,
/// powered by `ec_sim_dart`.
///
/// Provides 28 declarative backdrop components exposed through the unified
/// [EcBackdrop] factory namespace (25 animated Canvas2D backdrops implementing
/// [EcAnimatedBackdrop] and 3 SSR-safe static CSS/SVG backdrops), unified
/// [EcBackdropController] playback control, and CSS-idiomatic host components
/// ([EcBackdropBox] and [EcBackdropLayer]).
library;

export 'package:ec_sim_dart/ec_sim_dart.dart'
    show
        EcBirdShape,
        EcBirdsBoundary,
        EcBokehShape,
        EcGridPattern,
        EcPetalShape,
        EcSimAlignment,
        EcSimAxis;

export 'src/backdrop/ec_aurora_backdrop.dart';
export 'src/backdrop/ec_backdrop.dart';
export 'src/backdrop/ec_backdrop_controller.dart'
    show EcBackdropController, EcBackdropStatus;
export 'src/backdrop/ec_birds_backdrop.dart';
export 'src/backdrop/ec_blur_backdrop.dart';
export 'src/backdrop/ec_bokeh_backdrop.dart';
export 'src/backdrop/ec_caustics_backdrop.dart';
export 'src/backdrop/ec_dna_helix_backdrop.dart';
export 'src/backdrop/ec_fireflies_backdrop.dart';
export 'src/backdrop/ec_flow_field_backdrop.dart';
export 'src/backdrop/ec_game_of_life_backdrop.dart';
export 'src/backdrop/ec_grid_backdrop.dart';
export 'src/backdrop/ec_halftone_backdrop.dart';
export 'src/backdrop/ec_lightning_backdrop.dart';
export 'src/backdrop/ec_lissajous_backdrop.dart';
export 'src/backdrop/ec_low_poly_backdrop.dart';
export 'src/backdrop/ec_matrix_rain_backdrop.dart';
export 'src/backdrop/ec_metaballs_backdrop.dart';
export 'src/backdrop/ec_petals_backdrop.dart';
export 'src/backdrop/ec_plexus_backdrop.dart';
export 'src/backdrop/ec_radar_backdrop.dart';
export 'src/backdrop/ec_rain_backdrop.dart';
export 'src/backdrop/ec_ripple_backdrop.dart';
export 'src/backdrop/ec_snow_backdrop.dart';
export 'src/backdrop/ec_starfield_backdrop.dart';
export 'src/backdrop/ec_topographic_backdrop.dart';
export 'src/backdrop/ec_tv_noise_backdrop.dart';
export 'src/backdrop/ec_vignette_backdrop.dart';
export 'src/backdrop/ec_warp_backdrop.dart';
export 'src/backdrop/ec_wave_backdrop.dart';
export 'src/component/ec_backdrop_box.dart';
export 'src/component/ec_backdrop_layer.dart';
export 'src/component/ec_backdrop_size_behavior.dart';
