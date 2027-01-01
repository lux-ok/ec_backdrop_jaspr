// demo_model.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Shared mutable state contract for each interactive backdrop demo.
abstract class EcDemoModel {
  EcDemoModel({this.controller});

  /// Shared playback controller for animated effects (`null` for static).
  final EcBackdropController? controller;

  /// Human-readable display title.
  String get name;

  /// Factory member name on [EcBackdrop] (e.g. `'aurora'`).
  String get factoryName;

  /// Short one-line description shown in the preview card.
  String get summary;

  /// Whether this backdrop is static (no animation loop).
  bool get isStatic => controller == null;

  /// Default global opacity restored by [reset].
  double get defaultOpacity => 1.0;

  /// Current global opacity in `[0.0, 1.0]`.
  late double opacity = defaultOpacity;

  /// Builds the live backdrop component from current model parameters.
  Component buildBackdrop();

  /// Builds effect-specific parameter controls.
  List<Component> buildControls(VoidCallback onChanged);

  /// Generates a concise Dart snippet reflecting non-default parameters.
  String buildCode();

  /// Restores all parameters to defaults.
  void reset() {
    opacity = defaultOpacity;
  }

  /// Formats a constructor snippet from [args].
  String formatCall(Map<String, String> args) {
    final map = <String, String>{...args};
    if ((opacity - defaultOpacity).abs() > 0.005) {
      map['opacity'] = opacity.toStringAsFixed(2);
    }
    if (map.isEmpty) return 'EcBackdrop.$factoryName()';
    final body = map.entries.map((e) => '${e.key}: ${e.value}').join(', ');
    return 'EcBackdrop.$factoryName($body)';
  }
}

/// Curated named color palette preset for demo pickers.
class const EcColorPreset(final String name, final List<Color> colors);

/// Curated named single-color preset for demo pickers.
class const EcSingleColorPreset(final String name, final Color color);

/// Descriptor registering one backdrop in the demo catalog.
class const EcDemoDescriptor({
  required final String name,
  required final String factoryName,
  required final bool isStatic,
  required final EcDemoModel Function({EcBackdropController? controller})
  createModel,
});

/// Formats a CSS color list as a compact Dart literal.
String fmtColor(Color color) => "Color('${color.value}')";

String fmtColorList(List<Color> colors) =>
    '[${colors.map(fmtColor).join(', ')}]';

String fmtAlignment(EcSimAlignment a) {
  if (a == EcSimAlignment.topLeft) return 'EcSimAlignment.topLeft';
  if (a == EcSimAlignment.topCenter) return 'EcSimAlignment.topCenter';
  if (a == EcSimAlignment.topRight) return 'EcSimAlignment.topRight';
  if (a == EcSimAlignment.centerLeft) return 'EcSimAlignment.centerLeft';
  if (a == EcSimAlignment.center) return 'EcSimAlignment.center';
  if (a == EcSimAlignment.centerRight) return 'EcSimAlignment.centerRight';
  if (a == EcSimAlignment.bottomLeft) return 'EcSimAlignment.bottomLeft';
  if (a == EcSimAlignment.bottomCenter) return 'EcSimAlignment.bottomCenter';
  if (a == EcSimAlignment.bottomRight) return 'EcSimAlignment.bottomRight';
  return 'EcSimAlignment(${a.x.toStringAsFixed(2)}, ${a.y.toStringAsFixed(2)})';
}
