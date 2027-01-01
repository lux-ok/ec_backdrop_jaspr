// ec_backdrop_box.dart

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'ec_backdrop_size_behavior.dart';

/// A CSS-idiomatic host container component that isolates stacking contexts and
/// layers `color`, `background`, `backdrop` / `backdrops`, and padded
/// foreground `child` / `children`.
///
/// Every `EcBackdrop` renders as `position: absolute; inset: 0;
/// pointer-events: none`. Wrapping it in [EcBackdropBox] eliminates repeated
/// `position: relative`, `isolation: isolate`, `overflow: hidden`, and z-index
/// boilerplate while keeping pointer events passing cleanly through the
/// backdrop layer to `background` whenever foreground content does not
/// intercept them.
///
/// Layer order (bottom to top):
/// 1. Host element background [color] / [styles]
/// 2. [background] (`z-index: 0`)
/// 3. [backdrop] followed by [backdrops] (`z-index: 1`, `pointer-events: none`)
/// 4. [child] followed by [children] (`z-index: 2`, with [padding])
class const EcBackdropBox({
  super.key,

  /// Semantic HTML tag for the host container element (defaults to `'div'`).
  final String tag = 'div',

  /// Optional HTML `id` attribute for the host element.
  final String? id,

  /// Optional space-separated CSS class names for the host element.
  final String? classes,

  /// Additional CSS styles merged onto the host element after base layout
  /// defaults.
  final Styles? styles,

  /// Additional HTML attributes applied to the host element.
  final Map<String, String>? attributes,

  /// DOM event listeners attached to the host element.
  final Map<String, EventCallback>? events,

  /// Optional explicit CSS width for the host element.
  final Unit? width,

  /// Optional explicit CSS height for the host element.
  final Unit? height,

  /// Optional minimum CSS height for the host element.
  final Unit? minHeight,

  /// Padding applied **only** to foreground [child] / [children], never to
  /// [background] or [backdrop] / [backdrops].
  final Padding? padding,

  /// Solid background color painted beneath [background] and [backdrop].
  final Color? color,

  /// Optional border radius applied to the host element.
  final BorderRadius? borderRadius,

  /// Whether to clip overflowing layers using `overflow: hidden`.
  /// Defaults to `true`.
  final bool clip = true,

  /// Controls whether foreground content or [background] participates in
  /// normal document flow to size the box.
  /// Defaults to [EcBackdropSizeBehavior.fallback].
  final EcBackdropSizeBehavior sizeBehavior = EcBackdropSizeBehavior.fallback,

  /// Optional background component rendered beneath all backdrops (`z-index: 0`).
  final Component? background,

  /// Optional primary backdrop component rendered at `z-index: 1` with
  /// `pointer-events: none`.
  final Component? backdrop,

  /// Optional additional backdrop components stacked in order after [backdrop]
  /// inside the `z-index: 1` layer.
  final List<Component> backdrops = const [],

  /// Optional primary foreground component rendered above all backdrops
  /// (`z-index: 2`).
  final Component? child,

  /// Optional additional foreground components rendered in order after [child]
  /// inside the `z-index: 2` layer.
  final List<Component> children = const [],
}) extends StatelessComponent {
  /// Creates an [EcBackdropBox] sized to fill its positioned parent
  /// (`width: 100%; height: 100%`).
  const new expand({
    Key? key,
    String tag = 'div',
    String? id,
    String? classes,
    Styles? styles,
    Map<String, String>? attributes,
    Map<String, EventCallback>? events,
    Unit? minHeight,
    Padding? padding,
    Color? color,
    BorderRadius? borderRadius,
    bool clip = true,
    EcBackdropSizeBehavior sizeBehavior = EcBackdropSizeBehavior.fallback,
    Component? background,
    Component? backdrop,
    List<Component> backdrops = const [],
    Component? child,
    List<Component> children = const [],
  }) : this(
         key: key,
         tag: tag,
         id: id,
         classes: classes,
         styles: styles,
         attributes: attributes,
         events: events,
         width: const Unit.percent(100),
         height: const Unit.percent(100),
         minHeight: minHeight,
         padding: padding,
         color: color,
         borderRadius: borderRadius,
         clip: clip,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         backdrops: backdrops,
         child: child,
         children: children,
       );

  /// Creates a full-viewport [EcBackdropBox] (`width: 100%; min-height: 100vh`)
  /// suitable for hero sections and full-page layouts.
  const new viewport({
    Key? key,
    String tag = 'div',
    String? id,
    String? classes,
    Styles? styles,
    Map<String, String>? attributes,
    Map<String, EventCallback>? events,
    Unit? height,
    Padding? padding,
    Color? color,
    BorderRadius? borderRadius,
    bool clip = true,
    EcBackdropSizeBehavior sizeBehavior = EcBackdropSizeBehavior.fallback,
    Component? background,
    Component? backdrop,
    List<Component> backdrops = const [],
    Component? child,
    List<Component> children = const [],
  }) : this(
         key: key,
         tag: tag,
         id: id,
         classes: classes,
         styles: styles,
         attributes: attributes,
         events: events,
         width: const Unit.percent(100),
         height: height,
         minHeight: const Unit.vh(100),
         padding: padding,
         color: color,
         borderRadius: borderRadius,
         clip: clip,
         sizeBehavior: sizeBehavior,
         background: background,
         backdrop: backdrop,
         backdrops: backdrops,
         child: child,
         children: children,
       );

  @override
  Component build(BuildContext context) {
    final hasForeground = child != null || children.isNotEmpty;
    final hasBackground = background != null;
    final hasBackdrops = backdrop != null || backdrops.isNotEmpty;

    final backgroundInFlow = switch (sizeBehavior) {
      EcBackdropSizeBehavior.background => hasBackground,
      EcBackdropSizeBehavior.child => false,
      EcBackdropSizeBehavior.fallback => !hasForeground && hasBackground,
    };
    final foregroundInFlow = switch (sizeBehavior) {
      EcBackdropSizeBehavior.child => hasForeground,
      EcBackdropSizeBehavior.background => false,
      EcBackdropSizeBehavior.fallback => hasForeground,
    };

    final baseStyles = Styles(
      position: const Position.relative(),
      boxSizing: BoxSizing.borderBox,
      width: width,
      height: height,
      minHeight: minHeight,
      backgroundColor: color,
      radius: borderRadius,
      overflow: clip ? Overflow.hidden : null,
      raw: const {'isolation': 'isolate'},
    );

    final mergedStyles = styles == null
        ? baseStyles
        : Styles.combine([baseStyles, styles!]);

    final layers = <Component>[];

    if (hasBackground) {
      layers.add(
        div(
          attributes: const {'data-ec-layer': 'background'},
          styles: Styles(
            position: backgroundInFlow
                ? const Position.relative()
                : const Position.absolute(
                    top: Unit.zero,
                    left: Unit.zero,
                    right: Unit.zero,
                    bottom: Unit.zero,
                  ),
            zIndex: const ZIndex(0),
          ),
          [background!],
        ),
      );
    }

    if (hasBackdrops) {
      layers.add(
        div(
          attributes: const {
            'data-ec-layer': 'backdrop',
            'aria-hidden': 'true',
          },
          styles: const Styles(
            position: Position.absolute(
              top: Unit.zero,
              left: Unit.zero,
              right: Unit.zero,
              bottom: Unit.zero,
            ),
            zIndex: ZIndex(1),
            pointerEvents: PointerEvents.none,
            overflow: Overflow.hidden,
          ),
          [?backdrop, ...backdrops],
        ),
      );
    }

    if (hasForeground) {
      layers.add(
        div(
          attributes: const {'data-ec-layer': 'content'},
          styles: Styles(
            position: foregroundInFlow
                ? const Position.relative()
                : const Position.absolute(
                    top: Unit.zero,
                    left: Unit.zero,
                    right: Unit.zero,
                    bottom: Unit.zero,
                  ),
            zIndex: const ZIndex(2),
            padding: padding,
            boxSizing: BoxSizing.borderBox,
            width: 100.percent,
            height: foregroundInFlow ? null : 100.percent,
            pointerEvents: foregroundInFlow ? null : PointerEvents.none,
          ),
          [?child, ...children],
        ),
      );
    }

    return Component.element(
      tag: tag,
      id: id,
      classes: classes,
      styles: mergedStyles,
      attributes: attributes,
      events: events,
      children: layers,
    );
  }
}
