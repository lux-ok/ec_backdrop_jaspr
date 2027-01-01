// ec_blur_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_color.dart';

/// Frosted glass blur backdrop powered by CSS `backdrop-filter: blur(...)`.
///
/// Blurs content rendered behind this element with `pointer-events: none`
/// passthrough. Note that HTML/CSS `backdrop-filter` applies an isotropic blur
/// radius (using the average of `effectiveSigmaX` and `effectiveSigmaY` when
/// both are specified) and does not expose Flutter's `TileMode`.
///
/// At [opacity] `0.0` (or zero blur and no visible tint), returns
/// [Component.empty].
class const EcBlurBackdrop({
  super.key,

  /// Horizontal Gaussian blur sigma in CSS pixels. Must be `>= 0.0`.
  /// Defaults to `10.0`.
  final double sigmaX = EcSimBlurDefaults.sigmaX,

  /// Vertical Gaussian blur sigma in CSS pixels. Must be `>= 0.0` when
  /// provided. Defaults to [sigmaX] when `null`.
  final double? sigmaY,

  /// Optional translucent tint painted over the blurred region.
  final Color? color,

  /// Global blur strength and tint opacity multiplier in `[0.0, 1.0]`.
  /// Defaults to `1.0`.
  @override final double opacity = EcSimBlurDefaults.opacity,
}) extends StatelessComponent implements EcBackdrop {
  this
    : assert(sigmaX >= 0.0, 'sigmaX must be non-negative.'),
      assert(sigmaY == null || sigmaY >= 0.0, 'sigmaY must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  Component build(BuildContext context) {
    final tint = color;
    final spec = EcSimBlur(
      sigmaX: sigmaX,
      sigmaY: sigmaY,
      color: tint != null ? ecParseColor(tint).toArgb() : null,
      opacity: opacity,
    );
    if (!spec.isVisible) return const Component.empty();

    final radius = (spec.effectiveSigmaX + spec.effectiveSigmaY) * 0.5;
    final filterValue = radius > 0.0
        ? 'blur(${radius.toStringAsFixed(2)}px)'
        : 'none';
    final effectiveBg = tint != null
        ? Color(ecScaleCssColorOpacity(tint, opacity))
        : null;

    return div(
      attributes: const {'aria-hidden': 'true'},
      styles: Styles(
        position: const Position.absolute(
          top: Unit.zero,
          left: Unit.zero,
          right: Unit.zero,
          bottom: Unit.zero,
        ),
        pointerEvents: PointerEvents.none,
        backgroundColor: effectiveBg,
        raw: {
          if (radius > 0.0) 'backdrop-filter': filterValue,
          if (radius > 0.0) '-webkit-backdrop-filter': filterValue,
        },
      ),
      const [],
    );
  }
}
