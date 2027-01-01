// ec_birds_backdrop_test.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  group('EcBirdsBackdrop', () {
    testComponents(
      'renders SSR-safe canvas with pointer-events none by default',
      (tester) async {
        tester.pumpComponent(const EcBackdrop.birds());

        final canvasFinder = find.tag('canvas');
        expect(canvasFinder, findsOneComponent);

        final dom = canvasFinder.evaluate().single.component as DomComponent;
        expect(dom.styles?.properties['pointer-events'], 'none');
        expect(dom.styles?.properties['position'], 'absolute');
        expect(dom.styles?.properties['opacity'], '1.0');
        expect(dom.attributes?['aria-hidden'], 'true');
      },
    );

    testComponents('unmounts canvas cleanly at opacity 0.0', (tester) async {
      tester.pumpComponent(const EcBackdrop.birds(opacity: 0.0));
      expect(find.tag('canvas'), findsNothing);
    });

    testComponents('supports autoStart false and controller lifecycle', (
      tester,
    ) async {
      final controller = EcBackdropController();
      addTearDown(controller.dispose);

      tester.pumpComponent(
        EcBackdrop.birds(
          controller: controller,
          autoStart: false,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
        ),
      );

      expect(controller.isStopped, isTrue);
      expect(find.tag('canvas'), findsNothing);

      controller.start();
      await tester.pump();
      expect(controller.isRunning, isTrue);
      expect(find.tag('canvas'), findsOneComponent);

      controller.pause();
      await tester.pump();
      expect(controller.isPaused, isTrue);
      expect(find.tag('canvas'), findsOneComponent);

      controller.restart();
      await tester.pump();
      expect(controller.isRunning, isTrue);
      expect(find.tag('canvas'), findsOneComponent);

      controller.stop();
      await tester.pump();
      expect(controller.isStopped, isTrue);
      expect(find.tag('canvas'), findsNothing);
    });

    testComponents(
      'preserves mounted canvas and controller state across parent rebuilds',
      (tester) async {
        final controller = EcBackdropController();
        addTearDown(controller.dispose);

        tester.pumpComponent(
          EcBackdrop.birds(
            controller: controller,
            shape: EcBirdShape.silhouette,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
          ),
        );
        expect(controller.isRunning, isTrue);
        expect(find.tag('canvas'), findsOneComponent);

        tester.pumpComponent(
          EcBackdrop.birds(
            controller: controller,
            shape: EcBirdShape.swift,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
          ),
        );
        expect(controller.isRunning, isTrue);
        expect(find.tag('canvas'), findsOneComponent);

        controller.pause();
        await tester.pump();
        tester.pumpComponent(
          EcBackdrop.birds(
            controller: controller,
            shape: EcBirdShape.origami,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
          ),
        );
        expect(controller.isPaused, isTrue);
        expect(find.tag('canvas'), findsOneComponent);
      },
    );

    test('validates constructor assertions', () {
      expect(
        () => EcBackdrop.birds(birdCount: 0),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => EcBackdrop.birds(speed: -0.1),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => EcBackdrop.birds(opacity: 1.5),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
