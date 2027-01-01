// ec_grid_backdrop.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_color.dart';

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcGridPattern;

const Color _kDefaultGridColor = Color.rgba(
  (EcSimGridDefaults.color >> 16) & 0xFF,
  (EcSimGridDefaults.color >> 8) & 0xFF,
  EcSimGridDefaults.color & 0xFF,
  ((EcSimGridDefaults.color >> 24) & 0xFF) / 255.0,
);

/// Static geometric dot-matrix, hairline grid, or crosshair backdrop rendered
/// with an SSR-safe repeating inline SVG CSS background.
class const EcGridBackdrop({
  super.key,

  /// Pattern style to render. Defaults to [EcGridPattern.dots].
  final EcGridPattern pattern = EcSimGridDefaults.pattern,

  /// Center-to-center spacing between grid elements in CSS pixels.
  /// Must be positive. Defaults to `24.0`.
  final double spacing = EcSimGridDefaults.spacing,

  /// Foreground color of dots, lines, or crosshairs.
  final Color color = _kDefaultGridColor,

  /// Global opacity multiplier in `[0.0, 1.0]`. At `0.0`, returns
  /// [Component.empty]. Defaults to `1.0`.
  @override final double opacity = EcSimGridDefaults.opacity,

  /// Stroke width used by [EcGridPattern.lines] and [EcGridPattern.crosses]
  /// in CSS pixels. Must be positive. Defaults to `1.0`.
  final double strokeWidth = EcSimGridDefaults.strokeWidth,

  /// Dot radius used by [EcGridPattern.dots] in CSS pixels.
  /// Must be positive. Defaults to `1.5`.
  final double dotRadius = EcSimGridDefaults.dotRadius,

  /// Full width and height of each crosshair mark in [EcGridPattern.crosses]
  /// in CSS pixels. Must be positive. Defaults to `5.0`.
  final double crossSize = EcSimGridDefaults.crossSize,
}) extends StatelessComponent implements EcBackdrop {
  this
    : assert(spacing > 0.0, 'spacing must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(dotRadius > 0.0, 'dotRadius must be positive.'),
      assert(crossSize > 0.0, 'crossSize must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  static String _fmt(double v) {
    final rounded = v.roundToDouble();
    if (v == rounded) return rounded.toInt().toString();
    var text = v.toStringAsFixed(2);
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    return text;
  }

  String _buildSvgDataUri(String cssColor) {
    final s = _fmt(spacing);
    final half = _fmt(spacing * 0.5);
    final svg = switch (pattern) {
      EcGridPattern.dots =>
        '<svg xmlns="http://www.w3.org/2000/svg" width="$s" height="$s">'
            '<circle cx="$half" cy="$half" r="${_fmt(dotRadius)}" fill="$cssColor"/>'
            '</svg>',
      EcGridPattern.lines =>
        '<svg xmlns="http://www.w3.org/2000/svg" width="$s" height="$s">'
            '<path d="M $s 0 L 0 0 0 $s" fill="none" stroke="$cssColor" '
            'stroke-width="${_fmt(strokeWidth)}"/></svg>',
      EcGridPattern.crosses => () {
        final arm = crossSize * 0.5;
        final c = spacing * 0.5;
        return '<svg xmlns="http://www.w3.org/2000/svg" width="$s" height="$s">'
            '<path d="M ${_fmt(c - arm)} ${_fmt(c)} H ${_fmt(c + arm)} '
            'M ${_fmt(c)} ${_fmt(c - arm)} V ${_fmt(c + arm)}" '
            'fill="none" stroke="$cssColor" stroke-width="${_fmt(strokeWidth)}" '
            'stroke-linecap="round"/></svg>';
      }(),
    };
    return 'url("data:image/svg+xml,${Uri.encodeComponent(svg)}")';
  }

  @override
  Component build(BuildContext context) {
    if (opacity <= 0.0) return const Component.empty();
    final cssColor = ecCssColor(color);
    final dataUri = _buildSvgDataUri(cssColor);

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
        backgroundRepeat: BackgroundRepeat.repeat,
        backgroundSize: BackgroundSize.sides(spacing.px, spacing.px),
        raw: {'background-image': dataUri},
      ),
      const [],
    );
  }
}
