// ec_vignette_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_color.dart';

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcSimAlignment;

const Color _kDefaultVignetteColor = Color.rgba(
  (EcSimVignetteDefaults.color >> 16) & 0xFF,
  (EcSimVignetteDefaults.color >> 8) & 0xFF,
  EcSimVignetteDefaults.color & 0xFF,
  ((EcSimVignetteDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Radial vignette backdrop rendered with an SSR-safe CSS `radial-gradient`
/// that darkens or tints the outer edges while keeping [center] clear.
class const EcVignetteBackdrop({
  super.key,

  /// Outer edge tint color fading smoothly from transparent at [innerStop].
  final Color color = _kDefaultVignetteColor,

  /// Global opacity multiplier applied to [color]. Must be in `[0.0, 1.0]`.
  /// At `0.0`, returns [Component.empty]. Defaults to `1.0`.
  @override final double opacity = EcSimVignetteDefaults.opacity,

  /// Focal point kept clear inside the vignette.
  /// Defaults to [EcSimAlignment.center].
  final EcSimAlignment center = EcSimAlignment.center,

  /// Normalized radial gradient radius multiplier relative to the farthest
  /// side/corner falloff. Must be positive. Defaults to `1.0`.
  final double radius = EcSimVignetteDefaults.radius,

  /// Stop position in `[0.0, outerStop]` where the gradient begins fading
  /// from transparent toward [color]. Defaults to `0.35`.
  final double innerStop = EcSimVignetteDefaults.innerStop,

  /// Stop position in `[innerStop, 1.0]` where the gradient reaches full
  /// [color]. Defaults to `1.0`.
  final double outerStop = EcSimVignetteDefaults.outerStop,
}) extends StatelessComponent implements EcBackdrop {
  this
    : assert(radius > 0.0, 'radius must be positive.'),
      assert(
        innerStop >= 0.0 && innerStop <= outerStop && outerStop <= 1.0,
        'Stops must satisfy 0.0 <= innerStop <= outerStop <= 1.0.',
      ),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  Component build(BuildContext context) {
    if (opacity <= 0.0) return const Component.empty();

    final cssColor = ecCssColor(color);
    final innerPct = (innerStop * radius * 100.0).toStringAsFixed(2);
    final outerPct = (outerStop * radius * 100.0).toStringAsFixed(2);
    final gradient =
        'radial-gradient(circle at ${center.toCssPosition()}, '
        'transparent $innerPct%, $cssColor $outerPct%)';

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
        opacity: opacity,
        raw: {'background-image': gradient},
      ),
      const [],
    );
  }
}
