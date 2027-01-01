// ec_backdrop_color_test.dart

import 'package:ec_backdrop_jaspr/src/backdrop/ec_backdrop_color.dart';
import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:test/test.dart';

void main() {
  group('ec_backdrop_color', () {
    test('converts ARGB to CSS rgba() instead of #AARRGGBB hex', () {
      final color = ecColorFromArgb(const EcSimArgb(0x80123456));
      final css = ecCssColor(color);
      expect(css, startsWith('rgba(18, 52, 86, '));
      expect(css, isNot(contains('#')));
    });

    test('parses hex, rgb, rgba, hsl, and named colors', () {
      expect(ecParseColor(const Color('#f0a')), const EcRgba(255, 0, 170, 1.0));
      expect(
        ecParseColor(const Color('#11223380')).toArgb().alpha,
        closeTo(128, 1),
      );
      expect(
        ecParseColor(const Color.rgb(12, 34, 56)),
        const EcRgba(12, 34, 56, 1.0),
      );
      expect(
        ecParseColor(const Color.rgba(10, 20, 30, 0.5)),
        const EcRgba(10, 20, 30, 0.5),
      );
      expect(
        ecParseColor(const Color('hsl(0, 100%, 50%)')),
        const EcRgba(255, 0, 0, 1.0),
      );
      expect(ecParseColor(const Color('cyan')), const EcRgba(0, 255, 255, 1.0));
      expect(ecParseColor(const Color('transparent')), EcRgba.transparent);
    });

    test('supports EcRgba lerp and alpha scaling', () {
      const a = EcRgba(0, 100, 200, 1.0);
      const b = EcRgba(100, 200, 250, 0.0);
      final mid = a.lerp(b, 0.5);
      expect(mid.r, 50);
      expect(mid.g, 150);
      expect(mid.b, 225);
      expect(mid.a, closeTo(0.5, 0.001));
      expect(a.toCss(0.0), 'rgba(0, 100, 200, 0)');
    });
  });
}
