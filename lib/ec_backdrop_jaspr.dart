// ec_backdrop_jaspr.dart

/// High-performance, zero-allocation procedural animated backdrops for Jaspr,
/// powered by `ec_sim_dart`.
///
/// The `v0.0.1` preview ships the SSR-safe `<canvas>` runtime, unified
/// [EcBackdropController] playback control, and [EcBirdsBackdrop]
/// (`EcBackdrop.birds`).
library;

export 'src/backdrop/ec_backdrop.dart';
export 'src/backdrop/ec_backdrop_controller.dart'
    show EcBackdropController, EcBackdropStatus;
export 'src/backdrop/ec_birds_backdrop.dart';
