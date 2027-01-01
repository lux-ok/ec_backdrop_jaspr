// ec_backdrop_color.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';

/// Converts a packed `0xAARRGGBB` [EcSimArgb] value into a Jaspr CSS [Color]
/// using `rgba(r, g, b, a)`.
///
/// Avoids `Color.value(argb.value)` because CSS 8-digit hex uses `#RRGGBBAA`
/// byte order instead of ARGB.
Color ecColorFromArgb(EcSimArgb argb) =>
    Color.rgba(argb.red, argb.green, argb.blue, argb.alpha / 255.0);

/// Extracts the CSS color string representation of [color] for Canvas2D APIs.
String ecCssColor(Color color) => color.value;
