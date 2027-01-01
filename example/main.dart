// main.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

void main() {
  runApp(const BirdsBackdropExampleApp());
}

/// Interactive Jaspr example showcasing [EcBackdrop.birds] with
/// [EcBackdropController] playback controls, shape/boundary switching, and
/// background click passthrough verification.
class const BirdsBackdropExampleApp({super.key}) extends StatefulComponent {
  @override
  State<BirdsBackdropExampleApp> createState() =>
      _BirdsBackdropExampleAppState();
}

class _BirdsBackdropExampleAppState extends State<BirdsBackdropExampleApp> {
  late final EcBackdropController _controller;
  EcBackdropStatus _status = EcBackdropStatus.running;
  EcBirdShape _shape = EcBirdShape.swift;
  EcBirdsBoundary _boundary = EcBirdsBoundary.softTurn;
  int _backgroundTaps = 0;

  @override
  void initState() {
    super.initState();
    _controller = EcBackdropController(initialStatus: EcBackdropStatus.running);
    _status = _controller.status;
    _controller.addStatusListener(_handleStatusChange);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleStatusChange(EcBackdropStatus next) {
    if (!mounted) return;
    setState(() => _status = next);
  }

  Styles _buttonStyle({bool active = false, bool disabled = false}) => Styles(
    padding: Padding.symmetric(horizontal: 12.px, vertical: 6.px),
    radius: BorderRadius.circular(8.px),
    border: Border.all(
      color: active
          ? const Color.rgb(56, 189, 248)
          : const Color.rgba(255, 255, 255, 0.25),
      width: 1.px,
    ),
    backgroundColor: active
        ? const Color.rgba(56, 189, 248, 0.28)
        : const Color.rgba(255, 255, 255, 0.08),
    color: disabled
        ? const Color.rgba(255, 255, 255, 0.35)
        : const Color.rgb(226, 232, 240),
    fontSize: 13.px,
    cursor: disabled ? Cursor.notAllowed : Cursor.pointer,
  );

  Component _controlButton({
    required String label,
    required VoidCallback onPressed,
    bool active = false,
    bool disabled = false,
  }) => button(
    disabled: disabled,
    styles: _buttonStyle(active: active, disabled: disabled),
    onClick: onPressed,
    [Component.text(label)],
  );

  @override
  Component build(BuildContext context) {
    final (statusBg, statusFg) = switch (_status) {
      EcBackdropStatus.running => (
        const Color.rgba(56, 189, 248, 0.22),
        const Color.rgb(125, 211, 252),
      ),
      EcBackdropStatus.paused => (
        const Color.rgba(251, 191, 36, 0.22),
        const Color.rgb(253, 230, 138),
      ),
      EcBackdropStatus.stopped => (
        const Color.rgba(255, 255, 255, 0.14),
        const Color.rgba(255, 255, 255, 0.65),
      ),
    };

    return div(
      styles: Styles(
        position: const Position.relative(),
        width: 100.percent,
        height: 100.vh,
        backgroundColor: const Color.rgb(11, 17, 32),
        overflow: Overflow.hidden,
        color: const Color.rgb(226, 232, 240),
        fontFamily: const FontFamily.list([
          FontFamily('system-ui'),
          FontFamilies.sansSerif,
        ]),
      ),
      events: {'click': (_) => setState(() => _backgroundTaps++)},
      [
        EcBackdrop.birds(
          controller: _controller,
          birdCount: 48,
          shape: _shape,
          boundary: _boundary,
        ),
        div(
          styles: Styles(
            position: const Position.absolute(
              top: Unit.pixels(16),
              left: Unit.pixels(16),
            ),
            padding: Padding.symmetric(horizontal: 12.px, vertical: 8.px),
            radius: BorderRadius.circular(10.px),
            backgroundColor: const Color.rgba(15, 23, 42, 0.72),
            border: Border.all(
              color: const Color.rgba(255, 255, 255, 0.2),
              width: 1.px,
            ),
            fontSize: 13.px,
          ),
          events: {
            'click': (event) {
              event.stopPropagation();
              setState(() => _backgroundTaps = 0);
            },
          },
          [
            Component.text(
              'Background taps: $_backgroundTaps (click to reset)',
            ),
          ],
        ),
        div(
          styles: Styles(
            position: const Position.absolute(
              left: Unit.pixels(16),
              right: Unit.pixels(16),
              bottom: Unit.pixels(20),
            ),
            display: Display.flex,
            flexWrap: FlexWrap.wrap,
            justifyContent: JustifyContent.center,
            alignItems: AlignItems.center,
            gap: Gap.all(8.px),
            padding: Padding.symmetric(horizontal: 14.px, vertical: 12.px),
            radius: BorderRadius.circular(14.px),
            backgroundColor: const Color.rgba(15, 23, 42, 0.78),
            border: Border.all(
              color: const Color.rgba(255, 255, 255, 0.18),
              width: 1.px,
            ),
          ),
          events: {'click': (event) => event.stopPropagation()},
          [
            span(
              styles: Styles(
                padding: Padding.symmetric(horizontal: 10.px, vertical: 5.px),
                radius: BorderRadius.circular(999.px),
                backgroundColor: statusBg,
                color: statusFg,
                fontSize: 12.px,
                fontWeight: FontWeight.w600,
              ),
              [Component.text(_status.name)],
            ),
            _controlButton(
              label: 'Start',
              disabled: _status == EcBackdropStatus.running,
              onPressed: _controller.start,
            ),
            _controlButton(
              label: 'Pause',
              disabled: _status == EcBackdropStatus.paused,
              onPressed: _controller.pause,
            ),
            _controlButton(
              label: 'Stop',
              disabled: _status == EcBackdropStatus.stopped,
              onPressed: _controller.stop,
            ),
            _controlButton(
              label: 'Restart',
              disabled: _status == EcBackdropStatus.stopped,
              onPressed: _controller.restart,
            ),
            for (final shape in EcBirdShape.values)
              _controlButton(
                label: shape.name,
                active: _shape == shape,
                onPressed: () => setState(() => _shape = shape),
              ),
            _controlButton(
              label: 'boundary: ${_boundary.name}',
              active: _boundary == EcBirdsBoundary.wrap,
              onPressed: () => setState(
                () => _boundary = _boundary == EcBirdsBoundary.softTurn
                    ? EcBirdsBoundary.wrap
                    : EcBirdsBoundary.softTurn,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
