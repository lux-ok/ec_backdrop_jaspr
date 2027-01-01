// ec_backdrop_size_behavior.dart

/// Controls which slot determines the layout size of an `EcBackdropBox` along
/// axes that are not tightly constrained by explicit dimensions or CSS styles.
///
/// The `backdrop` / `backdrops` layer is always positioned passively to fill
/// the entire box (`position: absolute; inset: 0; pointer-events: none`).
/// `padding` always applies only to the foreground `child` / `children` layer,
/// never to `background` or `backdrop`.
enum EcBackdropSizeBehavior {
  /// Default behavior: uses foreground (`child` / `children`, including
  /// `padding`) in normal flow when present; falls back to `background`
  /// (full-bleed, without `padding`) when no foreground content is supplied;
  /// relies on explicit `width` / `height` / `minHeight` / `styles` when both
  /// are omitted.
  fallback,

  /// Always keeps foreground (`child` / `children`, including `padding`) in
  /// normal flow to drive the box size. `background` is always positioned
  /// absolutely behind the backdrop.
  child,

  /// Always keeps `background` (full-bleed, without `padding`) in normal flow
  /// to drive the box size. Foreground content (`child` / `children`) is
  /// positioned absolutely over the backdrop with `padding` and
  /// `box-sizing: border-box`.
  background,
}
