// ec_all_backdrops_test.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

typedef _AnimatedFactory = Component Function({
  double opacity,
  EcBackdropController? controller,
  bool autoStart,
  Duration fadeInDuration,
  Duration fadeOutDuration,
});

void main() {
  final animatedEntries = <String, _AnimatedFactory>{
    'aurora':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.aurora(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'birds':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.birds(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'bokeh':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.bokeh(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'caustics':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.caustics(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'dnaHelix':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.dnaHelix(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'fireflies':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.fireflies(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'flowField':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.flowField(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'gameOfLife':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.gameOfLife(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'halftone':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.halftone(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'lightning':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.lightning(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'lissajous':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.lissajous(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'lowPoly':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.lowPoly(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'matrixRain':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.matrixRain(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'metaballs':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.metaballs(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'petals':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.petals(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'plexus':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.plexus(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'radar':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.radar(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'rain':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.rain(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'ripple':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.ripple(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'snow':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.snow(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'starfield':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.starfield(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'topographic':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.topographic(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'tvNoise':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.tvNoise(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'warp':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.warp(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
    'wave':
        ({
          double opacity = 1.0,
          EcBackdropController? controller,
          bool autoStart = true,
          Duration fadeInDuration = Duration.zero,
          Duration fadeOutDuration = Duration.zero,
        }) => EcBackdrop.wave(
          opacity: opacity,
          controller: controller,
          autoStart: autoStart,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
        ),
  };

  group('All 25 animated backdrops', () {
    for (final entry in animatedEntries.entries) {
      testComponents('${entry.key}: SSR render, opacity 0, and lifecycle', (
        tester,
      ) async {
        final controller = EcBackdropController();
        addTearDown(controller.dispose);

        tester.pumpComponent(entry.value(controller: controller));
        final canvasFinder = find.tag('canvas');
        expect(canvasFinder, findsOneComponent);
        final dom = canvasFinder.evaluate().single.component as DomComponent;
        expect(dom.styles?.properties['pointer-events'], 'none');
        expect(dom.styles?.properties['position'], 'absolute');
        expect(dom.attributes?['aria-hidden'], 'true');

        controller.stop();
        await tester.pump();
        expect(find.tag('canvas'), findsNothing);

        controller.start();
        await tester.pump();
        expect(find.tag('canvas'), findsOneComponent);

        tester.pumpComponent(entry.value(opacity: 0.0, controller: controller));
        expect(find.tag('canvas'), findsNothing);
      });
    }
  });

  group('All 3 static backdrops', () {
    testComponents('blur renders CSS backdrop-filter and skips at opacity 0', (
      tester,
    ) async {
      tester.pumpComponent(
        const EcBackdrop.blur(sigmaX: 12.0, color: Color.rgba(0, 0, 0, 0.2)),
      );
      final divFinder = find.tag('div');
      expect(divFinder, findsOneComponent);
      final dom = divFinder.evaluate().single.component as DomComponent;
      expect(dom.styles?.properties['pointer-events'], 'none');
      expect(dom.styles?.properties['backdrop-filter'], contains('blur('));
      expect(dom.attributes?['aria-hidden'], 'true');

      tester.pumpComponent(const EcBackdrop.blur(opacity: 0.0));
      expect(find.tag('div'), findsNothing);
    });

    testComponents('grid renders repeating SVG patterns and skips at 0', (
      tester,
    ) async {
      for (final pattern in EcGridPattern.values) {
        tester.pumpComponent(EcBackdrop.grid(pattern: pattern, spacing: 28.0));
        final dom = find.tag('div').evaluate().single.component as DomComponent;
        expect(dom.styles?.properties['pointer-events'], 'none');
        expect(
          dom.styles?.properties['background-image'],
          contains('data:image/svg+xml'),
        );
        expect(dom.attributes?['aria-hidden'], 'true');
      }

      tester.pumpComponent(const EcBackdrop.grid(opacity: 0.0));
      expect(find.tag('div'), findsNothing);
    });

    testComponents('vignette renders CSS radial-gradient and skips at 0', (
      tester,
    ) async {
      tester.pumpComponent(
        const EcBackdrop.vignette(center: EcSimAlignment.topLeft, radius: 1.2),
      );
      final dom = find.tag('div').evaluate().single.component as DomComponent;
      expect(dom.styles?.properties['pointer-events'], 'none');
      expect(
        dom.styles?.properties['background-image'],
        contains('radial-gradient('),
      );
      expect(dom.attributes?['aria-hidden'], 'true');

      tester.pumpComponent(const EcBackdrop.vignette(opacity: 0.0));
      expect(find.tag('div'), findsNothing);
    });
  });
}
