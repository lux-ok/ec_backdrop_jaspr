// ec_backdrop_layer.dart

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Fixed full-viewport backdrop layer for Jaspr web apps.
///
/// Renders as `position: fixed; inset: 0; pointer-events: none;
/// overflow: hidden` behind (or at any custom [zIndex] relative to) page
/// content without wrapping the entire document tree.
class const EcBackdropLayer({
  super.key,

  /// Optional HTML `id` attribute for the fixed layer element.
  final String? id,

  /// Optional space-separated CSS class names for the fixed layer element.
  final String? classes,

  /// Additional CSS styles merged onto the fixed layer element.
  final Styles? styles,

  /// CSS `z-index` for stacking relative to page content. Defaults to `-1`.
  final int zIndex = -1,

  /// Optional solid background color painted beneath all backdrops.
  final Color? color,

  /// Optional primary backdrop component rendered inside the layer.
  final Component? backdrop,

  /// Optional additional backdrop components stacked in order after [backdrop].
  final List<Component> backdrops = const [],
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) {
    final baseStyles = Styles(
      position: const Position.fixed(
        top: Unit.zero,
        left: Unit.zero,
        right: Unit.zero,
        bottom: Unit.zero,
      ),
      zIndex: ZIndex(zIndex),
      pointerEvents: PointerEvents.none,
      overflow: Overflow.hidden,
      backgroundColor: color,
    );

    final mergedStyles = styles == null
        ? baseStyles
        : Styles.combine([baseStyles, styles!]);

    return div(
      id: id,
      classes: classes,
      attributes: const {
        'data-ec-layer': 'fixed-backdrop',
        'aria-hidden': 'true',
      },
      styles: mergedStyles,
      [?backdrop, ...backdrops],
    );
  }
}
