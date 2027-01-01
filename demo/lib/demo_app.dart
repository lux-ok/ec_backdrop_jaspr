// demo_app.dart

import 'dart:async';

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'demo_catalog.dart';
import 'demo_controls.dart';
import 'demo_model.dart';

enum _StageBg {
  slate('Slate', Color.rgb(11, 17, 32)),
  midnight('Midnight', Color.rgb(7, 11, 20)),
  black('Black', Color.rgb(0, 0, 0)),
  light('Light', Color.rgb(241, 245, 249)),
  gradient('Gradient', null),
  pattern('Pattern', Color.rgb(15, 23, 42));

  const _StageBg(this.label, this.color);
  final String label;
  final Color? color;
}

/// Responsive interactive gallery showcasing all 28 `ec_backdrop_jaspr`
/// backdrops and `EcBackdropBox` host layering.
class const EcBackdropDemoApp({super.key}) extends StatefulComponent {
  @override
  State<EcBackdropDemoApp> createState() => _EcBackdropDemoAppState();
}

class _EcBackdropDemoAppState extends State<EcBackdropDemoApp> {
  late final EcBackdropController _controller;
  final Map<int, EcDemoModel> _models = {};

  int _activeIndex = 0;
  EcBackdropStatus _status = EcBackdropStatus.running;
  String _search = '';
  bool _darkTheme = true;
  bool _sidebarOpen = false;
  bool _inspectorOpen = true;
  bool _showHeroCard = true;
  _StageBg _stageBg = _StageBg.slate;
  int _backgroundTaps = 0;
  bool _copied = false;
  Timer? _copyTimer;

  EcDemoModel _modelFor(int index) => _models.putIfAbsent(
    index,
    () => kEcBackdropDemos[index].createModel(controller: _controller),
  );

  @override
  void initState() {
    super.initState();
    _controller = EcBackdropController(initialStatus: EcBackdropStatus.running);
    _status = _controller.status;
    _controller.addStatusListener(_onStatusChange);

    if (kIsWeb) {
      final hash = web.window.location.hash.replaceFirst('#', '').trim();
      if (hash.isNotEmpty) {
        final match = kEcBackdropDemos.indexWhere(
          (d) => d.factoryName.toLowerCase() == hash.toLowerCase(),
        );
        if (match >= 0) _activeIndex = match;
      }
      if (web.window.innerWidth <= 960) {
        _inspectorOpen = false;
      }
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _controller.removeStatusListener(_onStatusChange);
    _controller.dispose();
    super.dispose();
  }

  void _onStatusChange(EcBackdropStatus next) {
    if (!mounted) return;
    setState(() => _status = next);
  }

  void _selectDemo(int index) {
    final desc = kEcBackdropDemos[index];
    if (!desc.isStatic && !_controller.isRunning) {
      _controller.start();
    }
    setState(() {
      _activeIndex = index;
      _sidebarOpen = false;
      _copied = false;
      if (desc.factoryName == 'blur' && _stageBg == _StageBg.slate) {
        _stageBg = _StageBg.gradient;
      }
    });
    if (kIsWeb) {
      web.window.history.replaceState(null, '', '#${desc.factoryName}');
    }
  }

  void _copyCode(String code) {
    if (kIsWeb) {
      try {
        web.window.navigator.clipboard.writeText(code);
      } catch (_) {}
    }
    _copyTimer?.cancel();
    setState(() => _copied = true);
    _copyTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _copied = false);
    });
  }

  @override
  Component build(BuildContext context) {
    final model = _modelFor(_activeIndex);
    final code = model.buildCode();
    final query = _search.trim().toLowerCase();

    final animatedEntries = <int>[];
    final staticEntries = <int>[];
    for (var idx = 0; idx < kEcBackdropDemos.length; idx++) {
      final desc = kEcBackdropDemos[idx];
      if (query.isNotEmpty &&
          !desc.name.toLowerCase().contains(query) &&
          !desc.factoryName.toLowerCase().contains(query)) {
        continue;
      }
      if (desc.isStatic) {
        staticEntries.add(idx);
      } else {
        animatedEntries.add(idx);
      }
    }

    final stageBgClass = switch (_stageBg) {
      _StageBg.pattern => 'stage-bg-pattern',
      _StageBg.gradient => 'stage-bg-gradient',
      _ => '',
    };

    final statusClass = switch (_status) {
      EcBackdropStatus.running => 'status-chip',
      EcBackdropStatus.paused => 'status-chip paused',
      EcBackdropStatus.stopped => 'status-chip stopped',
    };

    return div(classes: _darkTheme ? 'app-shell' : 'app-shell theme-light', [
      // Mobile sidebar scrim
      div(
        classes: _sidebarOpen ? 'backdrop-scrim open' : 'backdrop-scrim',
        events: {'click': (_) => setState(() => _sidebarOpen = false)},
        const [],
      ),

      // Left navigation sidebar
      aside(classes: _sidebarOpen ? 'sidebar open' : 'sidebar', [
        div(classes: 'sidebar-header', [
          div(classes: 'brand-row', [
            span(classes: 'brand-title', [Component.text('ec_backdrop_jaspr')]),
            span(classes: 'brand-badge', [Component.text('28')]),
          ]),
          input(
            type: InputType.search,
            classes: 'search-input',
            value: _search,
            attributes: const {'placeholder': 'Filter backdrops...'},
            onInput: (raw) => setState(() => _search = raw.toString()),
          ),
        ]),
        div(classes: 'sidebar-list', [
          if (animatedEntries.isNotEmpty) ...[
            div(classes: 'section-label', [
              Component.text('Animated (${animatedEntries.length})'),
            ]),
            for (final idx in animatedEntries) _buildNavItem(idx),
          ],
          if (staticEntries.isNotEmpty) ...[
            div(classes: 'section-label', [
              Component.text('Static (${staticEntries.length})'),
            ]),
            for (final idx in staticEntries) _buildNavItem(idx),
          ],
        ]),
        div(classes: 'sidebar-footer', [
          span([Component.text('Powered by ec_sim_dart')]),
          a(
            href: 'https://github.com/lux-ok/ec_backdrop_jaspr',
            target: Target.blank,
            [Component.text('GitHub')],
          ),
        ]),
      ]),

      // Main live stage powered by EcBackdropBox
      div(classes: 'stage-wrap', [
        EcBackdropBox.expand(
          classes: stageBgClass,
          color: _stageBg.color,
          events: {'click': (_) => setState(() => _backgroundTaps++)},
          background: _stageBg == _StageBg.gradient
              ? const div(
                  styles: Styles(
                    position: Position.absolute(
                      top: Unit.zero,
                      left: Unit.zero,
                      right: Unit.zero,
                      bottom: Unit.zero,
                    ),
                    display: Display.flex,
                    alignItems: AlignItems.center,
                    justifyContent: JustifyContent.center,
                    fontSize: Unit.pixels(96),
                    fontWeight: FontWeight.w800,
                    color: Color.rgba(255, 255, 255, 0.22),
                    raw: {'letter-spacing': '0.1em'},
                  ),
                  [Component.text('JASPR')],
                )
              : null,
          backdrop: model.buildBackdrop(),
          child: div(classes: 'stage-overlay', [
            // Top bar
            div(
              classes: 'top-bar',
              events: {'click': (e) => e.stopPropagation()},
              [
                div(classes: 'glass-pill', [
                  button(
                    classes: 'btn btn-icon mobile-only',
                    onClick: () => setState(() => _sidebarOpen = !_sidebarOpen),
                    [Component.text('Menu')],
                  ),
                  span(classes: 'stage-title', [Component.text(model.name)]),
                  span(classes: 'stage-factory', [
                    Component.text('.${model.factoryName}()'),
                  ]),
                ]),
                div(classes: 'glass-pill', [
                  span(
                    classes: 'tap-badge',
                    events: {
                      'click': (e) {
                        e.stopPropagation();
                        setState(() => _backgroundTaps = 0);
                      },
                    },
                    [Component.text('Taps: $_backgroundTaps')],
                  ),
                  button(
                    classes: _showHeroCard ? 'btn active' : 'btn',
                    onClick: () =>
                        setState(() => _showHeroCard = !_showHeroCard),
                    [Component.text('Card')],
                  ),
                  button(
                    classes: 'btn',
                    onClick: () => setState(() => _darkTheme = !_darkTheme),
                    [Component.text(_darkTheme ? 'Light' : 'Dark')],
                  ),
                  button(
                    classes: _inspectorOpen ? 'btn active' : 'btn',
                    onClick: () =>
                        setState(() => _inspectorOpen = !_inspectorOpen),
                    [Component.text('Controls')],
                  ),
                ]),
              ],
            ),

            // Optional floating hero preview card
            div(classes: 'preview-center', [
              if (_showHeroCard)
                div(
                  classes: 'hero-card',
                  events: {'click': (e) => e.stopPropagation()},
                  [
                    div(classes: 'hero-eyebrow', [
                      Component.text('ec_backdrop_jaspr'),
                    ]),
                    h1(classes: 'hero-title', [Component.text(model.name)]),
                    p(classes: 'hero-desc', [Component.text(model.summary)]),
                    div(classes: 'hero-stats', [
                      div(classes: 'hero-stat', [
                        div(classes: 'hero-stat-val', [Component.text('28')]),
                        div(classes: 'hero-stat-lbl', [
                          Component.text('Backdrops'),
                        ]),
                      ]),
                      div(classes: 'hero-stat', [
                        div(classes: 'hero-stat-val', [Component.text('SSR')]),
                        div(classes: 'hero-stat-lbl', [Component.text('Safe')]),
                      ]),
                      div(classes: 'hero-stat', [
                        div(classes: 'hero-stat-val', [Component.text('0')]),
                        div(classes: 'hero-stat-lbl', [
                          Component.text('GC Churn'),
                        ]),
                      ]),
                    ]),
                  ],
                ),
            ]),

            // Bottom controller dock + live code bar
            div(
              classes: 'bottom-area',
              events: {'click': (e) => e.stopPropagation()},
              [
                div(classes: 'dock', [
                  div(classes: 'dock-group', [
                    if (!model.isStatic) ...[
                      span(classes: statusClass, [
                        Component.text(_status.name),
                      ]),
                      button(
                        classes: 'btn',
                        disabled: _status == EcBackdropStatus.running,
                        onClick: _controller.start,
                        [Component.text('Start')],
                      ),
                      button(
                        classes: 'btn',
                        disabled: _status == EcBackdropStatus.paused,
                        onClick: _controller.pause,
                        [Component.text('Pause')],
                      ),
                      button(
                        classes: 'btn',
                        disabled: _status == EcBackdropStatus.stopped,
                        onClick: _controller.stop,
                        [Component.text('Stop')],
                      ),
                      button(
                        classes: 'btn',
                        disabled: _status == EcBackdropStatus.stopped,
                        onClick: _controller.restart,
                        [Component.text('Restart')],
                      ),
                    ] else
                      span(classes: 'status-chip', [Component.text('Static')]),
                  ]),
                  div(classes: 'dock-group', [
                    for (final bg in _StageBg.values)
                      button(
                        classes: _stageBg == bg ? 'btn active' : 'btn',
                        onClick: () => setState(() => _stageBg = bg),
                        [Component.text(bg.label)],
                      ),
                  ]),
                ]),
                div(classes: 'code-bar', [
                  span(classes: 'code-text', [Component.text(code)]),
                  button(
                    classes: _copied ? 'btn active' : 'btn',
                    onClick: () => _copyCode(code),
                    [Component.text(_copied ? 'Copied' : 'Copy')],
                  ),
                ]),
              ],
            ),
          ]),
        ),
      ]),

      // Right parameter inspector drawer
      if (_inspectorOpen)
        aside(classes: 'inspector', [
          div(classes: 'inspector-header', [
            span(classes: 'inspector-title', [Component.text('Parameters')]),
            div(classes: 'dock-group', [
              button(classes: 'btn', onClick: () => setState(model.reset), [
                Component.text('Reset'),
              ]),
              button(
                classes: 'btn btn-icon',
                onClick: () => setState(() => _inspectorOpen = false),
                [Component.text('×')],
              ),
            ]),
          ]),
          div(classes: 'inspector-body', [
            demoSlider(
              label: 'Global Opacity',
              value: model.opacity,
              min: 0.0,
              max: 1.0,
              step: 0.05,
              onChanged: (v) => setState(() => model.opacity = v),
            ),
            demoDivider(),
            ...model.buildControls(() => setState(() {})),
          ]),
        ]),
    ]);
  }

  Component _buildNavItem(int idx) {
    final desc = kEcBackdropDemos[idx];
    final active = idx == _activeIndex;
    return button(
      classes: active ? 'nav-item active' : 'nav-item',
      onClick: () => _selectDemo(idx),
      [Component.text(desc.name), span(classes: 'nav-dot', const [])],
    );
  }
}
