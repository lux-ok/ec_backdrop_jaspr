// ec_backdrop_controller_test.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:ec_backdrop_jaspr/src/backdrop/ec_backdrop_color.dart';
import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:test/test.dart';

void main() {
  group('EcBackdropController', () {
    test('defaults to stopped and transitions cleanly', () {
      final controller = EcBackdropController();
      addTearDown(controller.dispose);

      expect(controller.status, EcBackdropStatus.stopped);
      expect(controller.isStopped, isTrue);
      expect(controller.hasExplicitStatus, isFalse);

      final statuses = <EcBackdropStatus>[];
      var commandCount = 0;
      controller
        ..addStatusListener(statuses.add)
        ..addCommandListener(() => commandCount++);

      controller.start();
      expect(controller.isRunning, isTrue);
      expect(controller.hasExplicitStatus, isTrue);

      controller.pause();
      expect(controller.isPaused, isTrue);

      controller.toggle();
      expect(controller.isRunning, isTrue);

      final prevRev = controller.resetRevision;
      controller.restart();
      expect(controller.isRunning, isTrue);
      expect(controller.resetRevision, greaterThan(prevRev));

      controller.stop();
      expect(controller.isStopped, isTrue);

      expect(statuses, [
        EcBackdropStatus.running,
        EcBackdropStatus.paused,
        EcBackdropStatus.running,
        EcBackdropStatus.stopped,
      ]);
      expect(commandCount, greaterThan(0));
    });

    test(
      'resolveInitialStatus only applies when no explicit status exists',
      () {
        final auto = EcBackdropController();
        addTearDown(auto.dispose);
        auto.resolveInitialStatus(autoStart: true);
        expect(auto.isRunning, isTrue);

        final paused = EcBackdropController(
          initialStatus: EcBackdropStatus.paused,
        );
        addTearDown(paused.dispose);
        paused.resolveInitialStatus(autoStart: true);
        expect(paused.isPaused, isTrue);
      },
    );

    test('dispose clears listeners and ignores subsequent commands', () {
      final controller = EcBackdropController();
      var calls = 0;
      controller.addStatusListener((_) => calls++);

      controller.dispose();
      expect(controller.isDisposed, isTrue);

      controller.start();
      controller.pause();
      controller.stop();
      controller.restart();
      controller.toggle();
      expect(calls, 0);
    });
  });

  group('ec_backdrop_color', () {
    test('converts ARGB to CSS rgba() instead of #AARRGGBB hex', () {
      final color = ecColorFromArgb(const EcSimArgb(0x80123456));
      final css = ecCssColor(color);
      expect(css, startsWith('rgba(18, 52, 86, '));
      expect(css, isNot(contains('#')));
    });
  });
}
