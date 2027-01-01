// demo_controls.dart

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'demo_model.dart';

/// Builds a labeled range slider control.
Component demoSlider({
  required String label,
  required double value,
  required double min,
  required double max,
  double step = 0.05,
  required ValueChanged<double> onChanged,
  String Function(double value)? format,
}) {
  final display = format != null ? format(value) : value.toStringAsFixed(2);
  return div(classes: 'ctrl-group', [
    div(classes: 'ctrl-row', [
      span(classes: 'ctrl-label', [Component.text(label)]),
      span(classes: 'ctrl-value', [Component.text(display)]),
    ]),
    input(
      type: InputType.range,
      classes: 'ctrl-range',
      value: value.toString(),
      attributes: {
        'min': min.toString(),
        'max': max.toString(),
        'step': step.toString(),
      },
      onInput: (raw) {
        final parsed = double.tryParse(raw.toString());
        if (parsed != null) onChanged(parsed.clamp(min, max));
      },
    ),
  ]);
}

/// Builds a labeled integer range slider control.
Component demoIntSlider({
  required String label,
  required int value,
  required int min,
  required int max,
  int step = 1,
  required ValueChanged<int> onChanged,
}) => demoSlider(
  label: label,
  value: value.toDouble(),
  min: min.toDouble(),
  max: max.toDouble(),
  step: step.toDouble(),
  format: (v) => v.round().toString(),
  onChanged: (v) => onChanged(v.round()),
);

/// Builds a labeled boolean toggle row.
Component demoToggle({
  required String label,
  required bool value,
  required ValueChanged<bool> onChanged,
}) => div(classes: 'ctrl-row', [
  span(classes: 'ctrl-label', [Component.text(label)]),
  button(
    classes: value ? 'btn active' : 'btn',
    onClick: () => onChanged(!value),
    [Component.text(value ? 'On' : 'Off')],
  ),
]);

/// Builds a labeled segmented choice control for enums or short options.
Component demoChoices<T>({
  required String label,
  required T value,
  required List<T> options,
  required String Function(T option) labelOf,
  required ValueChanged<T> onChanged,
}) => div(classes: 'ctrl-group', [
  span(classes: 'ctrl-label', [Component.text(label)]),
  div(classes: 'ctrl-segment', [
    for (final option in options)
      button(
        classes: option == value ? 'btn active' : 'btn',
        onClick: () => onChanged(option),
        [Component.text(labelOf(option))],
      ),
  ]),
]);

/// Builds a curated multi-color palette picker.
Component demoPalettePicker({
  required String label,
  required List<EcColorPreset> presets,
  required int selectedIndex,
  required ValueChanged<int> onSelected,
}) => div(classes: 'ctrl-group', [
  span(classes: 'ctrl-label', [Component.text(label)]),
  div(classes: 'swatch-row', [
    for (var idx = 0; idx < presets.length; idx++)
      button(
        classes: idx == selectedIndex ? 'swatch-btn active' : 'swatch-btn',
        onClick: () => onSelected(idx),
        [
          span(classes: 'swatch-dots', [
            for (final c in presets[idx].colors.take(4))
              span(
                classes: 'swatch-dot',
                styles: Styles(backgroundColor: c),
                const [],
              ),
          ]),
          Component.text(presets[idx].name),
        ],
      ),
  ]),
]);

/// Builds a curated single-color swatch picker.
Component demoColorPicker({
  required String label,
  required List<EcSingleColorPreset> presets,
  required int selectedIndex,
  required ValueChanged<int> onSelected,
}) => div(classes: 'ctrl-group', [
  span(classes: 'ctrl-label', [Component.text(label)]),
  div(classes: 'swatch-row', [
    for (var idx = 0; idx < presets.length; idx++)
      button(
        classes: idx == selectedIndex ? 'swatch-btn active' : 'swatch-btn',
        onClick: () => onSelected(idx),
        [
          span(
            classes: 'swatch-dot',
            styles: Styles(backgroundColor: presets[idx].color),
            const [],
          ),
          Component.text(presets[idx].name),
        ],
      ),
  ]),
]);

/// Builds a subtle horizontal divider between control groups.
Component demoDivider() => div(classes: 'ctrl-divider', const []);
