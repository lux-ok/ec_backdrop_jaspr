// ec_backdrop_color.dart

import 'dart:math' as math;

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// Converts a packed `0xAARRGGBB` [EcSimArgb] value into a Jaspr CSS [Color]
/// using `rgba(r, g, b, a)`.
///
/// Avoids `Color.value(argb.value)` because CSS 8-digit hex uses `#RRGGBBAA`
/// byte order instead of ARGB.
Color ecColorFromArgb(EcSimArgb argb) =>
    Color.rgba(argb.red, argb.green, argb.blue, argb.alpha / 255.0);

/// Formats a packed `0xAARRGGBB` [EcSimArgb] directly as a CSS `rgba(...)`
/// string.
String ecArgbToCss(EcSimArgb argb) => argb.toCssRgba();

/// Extracts the CSS color string representation of [color] for Canvas2D APIs.
String ecCssColor(Color color) => color.value;

/// Immutable RGBA color representation for zero-allocation Canvas2D rendering,
/// alpha scaling, and interpolation.
class const EcRgba(final int r, final int g, final int b, final double a) {
  /// Constructs an [EcRgba] from a packed `0xAARRGGBB` [EcSimArgb] value.
  factory EcRgba.fromArgb(EcSimArgb argb) =>
      EcRgba(argb.red, argb.green, argb.blue, argb.alpha / 255.0);

  /// Fully transparent black.
  static const transparent = EcRgba(0, 0, 0, 0.0);

  /// Opaque white.
  static const white = EcRgba(255, 255, 255, 1.0);

  /// Converts this color to a packed `0xAARRGGBB` [EcSimArgb] integer.
  EcSimArgb toArgb() => EcSimArgb.fromARGB(
    (a.clamp(0.0, 1.0) * 255.0).round(),
    r.clamp(0, 255),
    g.clamp(0, 255),
    b.clamp(0, 255),
  );

  /// Returns a copy with its alpha channel replaced by [alpha] clamped to
  /// `[0.0, 1.0]`.
  EcRgba withAlpha(double alpha) => EcRgba(r, g, b, alpha.clamp(0.0, 1.0));

  /// Returns a copy with its alpha channel multiplied by [factor].
  EcRgba scaleAlpha(double factor) =>
      EcRgba(r, g, b, (a * factor).clamp(0.0, 1.0));

  /// Linearly interpolates between `this` and [other] by [t] in `[0.0, 1.0]`.
  EcRgba lerp(EcRgba other, double t) {
    final ct = t.clamp(0.0, 1.0);
    return EcRgba(
      (r + (other.r - r) * ct).round().clamp(0, 255),
      (g + (other.g - g) * ct).round().clamp(0, 255),
      (b + (other.b - b) * ct).round().clamp(0, 255),
      (a + (other.a - a) * ct).clamp(0.0, 1.0),
    );
  }

  /// Formats this color as a CSS `rgba(r, g, b, a)` string, optionally
  /// multiplying alpha by [alphaScale].
  String toCss([double alphaScale = 1.0]) {
    final effective = (a * alphaScale).clamp(0.0, 1.0);
    final aStr = effective == 0.0
        ? '0'
        : effective == 1.0
        ? '1'
        : effective.toStringAsFixed(4);
    return 'rgba($r, $g, $b, $aStr)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EcRgba &&
          other.r == r &&
          other.g == g &&
          other.b == b &&
          other.a == a;

  @override
  int get hashCode => Object.hash(r, g, b, a);

  @override
  String toString() => 'EcRgba($r, $g, $b, $a)';
}

/// Parses a Jaspr CSS [Color] into an [EcRgba].
///
/// Supports `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb(...)`, `rgba(...)`,
/// `hsl(...)`, `hsla(...)`, and common CSS named colors in pure Dart (SSR-safe).
/// On web, falls back to a 1x1 offscreen `<canvas>` for exotic CSS color
/// syntaxes (such as `oklch(...)` or `color-mix(...)`).
EcRgba ecParseColor(Color color) {
  final raw = color.value.trim().toLowerCase();
  if (raw.isEmpty || raw == 'transparent') return EcRgba.transparent;

  if (raw.startsWith('#')) {
    final parsed = _parseHex(raw.substring(1));
    if (parsed != null) return parsed;
  } else if (raw.startsWith('rgba(') && raw.endsWith(')')) {
    final parsed = _parseRgb(raw.substring(5, raw.length - 1));
    if (parsed != null) return parsed;
  } else if (raw.startsWith('rgb(') && raw.endsWith(')')) {
    final parsed = _parseRgb(raw.substring(4, raw.length - 1));
    if (parsed != null) return parsed;
  } else if (raw.startsWith('hsla(') && raw.endsWith(')')) {
    final parsed = _parseHsl(raw.substring(5, raw.length - 1));
    if (parsed != null) return parsed;
  } else if (raw.startsWith('hsl(') && raw.endsWith(')')) {
    final parsed = _parseHsl(raw.substring(4, raw.length - 1));
    if (parsed != null) return parsed;
  } else {
    final named = _kNamedColors[raw];
    if (named != null) return EcRgba.fromArgb(EcSimArgb(named));
  }

  if (kIsWeb) {
    final probed = _probeColorViaCanvas(color.value);
    if (probed != null) return probed;
  }

  return EcRgba.white;
}

/// Formats [color] as a CSS `rgba(...)` string with its alpha multiplied by
/// [opacity].
String ecScaleCssColorOpacity(Color color, double opacity) =>
    ecParseColor(color).toCss(opacity);

EcRgba? _parseHex(String hex) {
  if (hex.length == 3 || hex.length == 4) {
    final r = int.tryParse('${hex[0]}${hex[0]}', radix: 16);
    final g = int.tryParse('${hex[1]}${hex[1]}', radix: 16);
    final b = int.tryParse('${hex[2]}${hex[2]}', radix: 16);
    final a = hex.length == 4
        ? int.tryParse('${hex[3]}${hex[3]}', radix: 16)
        : 255;
    if (r == null || g == null || b == null || a == null) return null;
    return EcRgba(r, g, b, a / 255.0);
  }
  if (hex.length == 6 || hex.length == 8) {
    final r = int.tryParse(hex.substring(0, 2), radix: 16);
    final g = int.tryParse(hex.substring(2, 4), radix: 16);
    final b = int.tryParse(hex.substring(4, 6), radix: 16);
    final a = hex.length == 8
        ? int.tryParse(hex.substring(6, 8), radix: 16)
        : 255;
    if (r == null || g == null || b == null || a == null) return null;
    return EcRgba(r, g, b, a / 255.0);
  }
  return null;
}

EcRgba? _parseRgb(String body) {
  final slashParts = body.split('/');
  final channelsPart = slashParts[0].trim();
  final parts = channelsPart.contains(',')
      ? channelsPart.split(',').map((e) => e.trim()).toList()
      : channelsPart.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.length < 3) return null;

  final r = _parseRgbChannel(parts[0]);
  final g = _parseRgbChannel(parts[1]);
  final b = _parseRgbChannel(parts[2]);
  if (r == null || g == null || b == null) return null;

  var a = 1.0;
  if (slashParts.length == 2) {
    a = _parseAlpha(slashParts[1].trim()) ?? 1.0;
  } else if (parts.length >= 4) {
    a = _parseAlpha(parts[3]) ?? 1.0;
  }
  return EcRgba(r, g, b, a);
}

int? _parseRgbChannel(String token) {
  if (token.endsWith('%')) {
    final v = double.tryParse(token.substring(0, token.length - 1));
    if (v == null) return null;
    return (v * 2.55).round().clamp(0, 255);
  }
  final v = double.tryParse(token);
  if (v == null) return null;
  return v.round().clamp(0, 255);
}

double? _parseAlpha(String token) {
  if (token.endsWith('%')) {
    final v = double.tryParse(token.substring(0, token.length - 1));
    if (v == null) return null;
    return (v / 100.0).clamp(0.0, 1.0);
  }
  final v = double.tryParse(token);
  if (v == null) return null;
  return v.clamp(0.0, 1.0);
}

EcRgba? _parseHsl(String body) {
  final slashParts = body.split('/');
  final channelsPart = slashParts[0].trim();
  final parts = channelsPart.contains(',')
      ? channelsPart.split(',').map((e) => e.trim()).toList()
      : channelsPart.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.length < 3) return null;

  final hDeg = _parseAngleDeg(parts[0]);
  final s = _parsePercent(parts[1]);
  final l = _parsePercent(parts[2]);
  if (hDeg == null || s == null || l == null) return null;

  var a = 1.0;
  if (slashParts.length == 2) {
    a = _parseAlpha(slashParts[1].trim()) ?? 1.0;
  } else if (parts.length >= 4) {
    a = _parseAlpha(parts[3]) ?? 1.0;
  }

  final h = ((hDeg % 360.0) + 360.0) % 360.0;
  final c = (1.0 - (2.0 * l - 1.0).abs()) * s;
  final x = c * (1.0 - ((h / 60.0) % 2.0 - 1.0).abs());
  final m = l - c * 0.5;

  final (r1, g1, b1) = switch (h ~/ 60) {
    0 => (c, x, 0.0),
    1 => (x, c, 0.0),
    2 => (0.0, c, x),
    3 => (0.0, x, c),
    4 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };

  return EcRgba(
    ((r1 + m) * 255.0).round().clamp(0, 255),
    ((g1 + m) * 255.0).round().clamp(0, 255),
    ((b1 + m) * 255.0).round().clamp(0, 255),
    a,
  );
}

double? _parseAngleDeg(String token) {
  if (token.endsWith('deg')) {
    return double.tryParse(token.substring(0, token.length - 3));
  }
  if (token.endsWith('turn')) {
    final v = double.tryParse(token.substring(0, token.length - 4));
    return v == null ? null : v * 360.0;
  }
  if (token.endsWith('rad')) {
    final v = double.tryParse(token.substring(0, token.length - 3));
    return v == null ? null : v * (180.0 / math.pi);
  }
  if (token.endsWith('grad')) {
    final v = double.tryParse(token.substring(0, token.length - 4));
    return v == null ? null : v * 0.9;
  }
  return double.tryParse(token);
}

double? _parsePercent(String token) {
  final clean = token.endsWith('%')
      ? token.substring(0, token.length - 1)
      : token;
  final v = double.tryParse(clean);
  if (v == null) return null;
  return (v / 100.0).clamp(0.0, 1.0);
}

web.CanvasRenderingContext2D? _probeContext;

EcRgba? _probeColorViaCanvas(String cssColor) {
  try {
    var ctx = _probeContext;
    if (ctx == null) {
      final canvas =
          web.document.createElement('canvas') as web.HTMLCanvasElement;
      canvas.width = 1;
      canvas.height = 1;
      ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
      _probeContext = ctx;
    }
    if (ctx == null) return null;
    ctx.clearRect(0, 0, 1, 1);
    ctx.fillStyle = cssColor.toJS;
    ctx.fillRect(0, 0, 1, 1);
    final data = ctx.getImageData(0, 0, 1, 1).data.toDart;
    if (data.length < 4) return null;
    return EcRgba(data[0], data[1], data[2], data[3] / 255.0);
  } catch (_) {
    return null;
  }
}

const Map<String, int> _kNamedColors = {
  'aliceblue': 0xFFF0F8FF,
  'aqua': 0xFF00FFFF,
  'aquamarine': 0xFF7FFFD4,
  'azure': 0xFFF0FFFF,
  'beige': 0xFFF5F5DC,
  'black': 0xFF000000,
  'blue': 0xFF0000FF,
  'blueviolet': 0xFF8A2BE2,
  'brown': 0xFFA52A2A,
  'chartreuse': 0xFF7FFF00,
  'chocolate': 0xFFD2691E,
  'coral': 0xFFFF7F50,
  'cornflowerblue': 0xFF6495ED,
  'crimson': 0xFFDC143C,
  'cyan': 0xFF00FFFF,
  'darkblue': 0xFF00008B,
  'darkcyan': 0xFF008B8B,
  'darkgray': 0xFFA9A9A9,
  'darkgreen': 0xFF006400,
  'darkgrey': 0xFFA9A9A9,
  'darkorange': 0xFFFF8C00,
  'darkred': 0xFF8B0000,
  'deeppink': 0xFFFF1493,
  'deepskyblue': 0xFF00BFFF,
  'dimgray': 0xFF696969,
  'dimgrey': 0xFF696969,
  'dodgerblue': 0xFF1E90FF,
  'firebrick': 0xFFB22222,
  'forestgreen': 0xFF228B22,
  'fuchsia': 0xFFFF00FF,
  'gold': 0xFFFFD700,
  'gray': 0xFF808080,
  'green': 0xFF008000,
  'grey': 0xFF808080,
  'hotpink': 0xFFFF69B4,
  'indigo': 0xFF4B0082,
  'ivory': 0xFFFFFFF0,
  'lavender': 0xFFE6E6FA,
  'lightblue': 0xFFADD8E6,
  'lightgray': 0xFFD3D3D3,
  'lightgreen': 0xFF90EE90,
  'lightgrey': 0xFFD3D3D3,
  'lightpink': 0xFFFFB6C1,
  'lightsalmon': 0xFFFFA07A,
  'lightseagreen': 0xFF20B2AA,
  'lightskyblue': 0xFF87CEFA,
  'lime': 0xFF00FF00,
  'limegreen': 0xFF32CD32,
  'magenta': 0xFFFF00FF,
  'maroon': 0xFF800000,
  'midnightblue': 0xFF191970,
  'navy': 0xFF000080,
  'olive': 0xFF808000,
  'orange': 0xFFFFA500,
  'orangered': 0xFFFF4500,
  'orchid': 0xFFDA70D6,
  'pink': 0xFFFFC0CB,
  'plum': 0xFFDDA0DD,
  'purple': 0xFF800080,
  'rebeccapurple': 0xFF663399,
  'red': 0xFFFF0000,
  'royalblue': 0xFF4169E1,
  'salmon': 0xFFFA8072,
  'seagreen': 0xFF2E8B57,
  'silver': 0xFFC0C0C0,
  'skyblue': 0xFF87CEEB,
  'slateblue': 0xFF6A5ACD,
  'slategray': 0xFF708090,
  'slategrey': 0xFF708090,
  'springgreen': 0xFF00FF7F,
  'steelblue': 0xFF4682B4,
  'teal': 0xFF008080,
  'tomato': 0xFFFF6347,
  'turquoise': 0xFF40E0D0,
  'violet': 0xFFEE82EE,
  'white': 0xFFFFFFFF,
  'whitesmoke': 0xFFF5F5F5,
  'yellow': 0xFFFFFF00,
  'yellowgreen': 0xFF9ACD32,
};
