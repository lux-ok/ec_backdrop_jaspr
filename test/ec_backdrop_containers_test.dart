// ec_backdrop_containers_test.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  group('EcBackdropBox', () {
    testComponents(
      'renders isolated layers with pointer-events none backdrop',
      (tester) async {
        tester.pumpComponent(
          EcBackdropBox(
            tag: 'section',
            width: 320.px,
            height: 180.px,
            padding: Padding.all(16.px),
            color: const Color.rgb(11, 17, 32),
            background: div(attributes: const {'data-test': 'bg'}, const []),
            backdrop: const EcBackdrop.grid(),
            backdrops: const [EcBackdrop.vignette()],
            child: div(
              attributes: const {'data-test': 'fg'},
              [Component.text('Hello')],
            ),
          ),
        );

        final host =
            find.tag('section').evaluate().single.component as DomComponent;
        expect(host.styles?.properties['position'], 'relative');
        expect(host.styles?.properties['isolation'], 'isolate');
        expect(host.styles?.properties['overflow'], 'hidden');
        expect(host.styles?.properties['width'], '320px');
        expect(host.styles?.properties['height'], '180px');
        expect(host.styles?.properties['padding'], isNull);

        final bgLayer = find.byComponentPredicate(
          (c) =>
              c is DomComponent &&
              c.attributes?['data-ec-layer'] == 'background',
        );
        final backdropLayer = find.byComponentPredicate(
          (c) =>
              c is DomComponent && c.attributes?['data-ec-layer'] == 'backdrop',
        );
        final contentLayer = find.byComponentPredicate(
          (c) =>
              c is DomComponent && c.attributes?['data-ec-layer'] == 'content',
        );

        expect(bgLayer, findsOneComponent);
        expect(backdropLayer, findsOneComponent);
        expect(contentLayer, findsOneComponent);

        final bgDom = bgLayer.evaluate().single.component as DomComponent;
        final bdDom = backdropLayer.evaluate().single.component as DomComponent;
        final fgDom = contentLayer.evaluate().single.component as DomComponent;

        expect(bgDom.styles?.properties['position'], 'absolute');
        expect(bgDom.styles?.properties['z-index'], '0');
        expect(bdDom.styles?.properties['position'], 'absolute');
        expect(bdDom.styles?.properties['z-index'], '1');
        expect(bdDom.styles?.properties['pointer-events'], 'none');
        expect(fgDom.styles?.properties['position'], 'relative');
        expect(fgDom.styles?.properties['z-index'], '2');
        expect(fgDom.styles?.properties['padding'], '16px');
      },
    );

    testComponents('supports EcBackdropSizeBehavior.background', (
      tester,
    ) async {
      tester.pumpComponent(
        EcBackdropBox(
          sizeBehavior: EcBackdropSizeBehavior.background,
          background: div(attributes: const {'data-test': 'bg'}, const []),
          backdrop: const EcBackdrop.vignette(),
          child: div(attributes: const {'data-test': 'fg'}, const []),
        ),
      );

      final bgDom =
          find
                  .byComponentPredicate(
                    (c) =>
                        c is DomComponent &&
                        c.attributes?['data-ec-layer'] == 'background',
                  )
                  .evaluate()
                  .single
                  .component
              as DomComponent;
      final fgDom =
          find
                  .byComponentPredicate(
                    (c) =>
                        c is DomComponent &&
                        c.attributes?['data-ec-layer'] == 'content',
                  )
                  .evaluate()
                  .single
                  .component
              as DomComponent;

      expect(bgDom.styles?.properties['position'], 'relative');
      expect(fgDom.styles?.properties['position'], 'absolute');
      expect(fgDom.styles?.properties['pointer-events'], 'none');
    });

    testComponents('supports expand and viewport constructors', (tester) async {
      tester.pumpComponent(
        const EcBackdropBox.viewport(backdrop: EcBackdrop.grid()),
      );
      final host = find.tag('div').evaluate().first.component as DomComponent;
      expect(host.styles?.properties['width'], '100%');
      expect(host.styles?.properties['min-height'], '100vh');

      tester.pumpComponent(
        const EcBackdropBox.expand(backdrop: EcBackdrop.grid()),
      );
      final expanded =
          find.tag('div').evaluate().first.component as DomComponent;
      expect(expanded.styles?.properties['width'], '100%');
      expect(expanded.styles?.properties['height'], '100%');
    });
  });

  group('EcBackdropLayer', () {
    testComponents('renders fixed non-interactive layer behind content', (
      tester,
    ) async {
      tester.pumpComponent(
        const EcBackdropLayer(
          zIndex: -2,
          backdrop: EcBackdrop.aurora(),
          backdrops: [EcBackdrop.grid()],
        ),
      );

      final layer =
          find
                  .byComponentPredicate(
                    (c) =>
                        c is DomComponent &&
                        c.attributes?['data-ec-layer'] == 'fixed-backdrop',
                  )
                  .evaluate()
                  .single
                  .component
              as DomComponent;
      expect(layer.styles?.properties['position'], 'fixed');
      expect(layer.styles?.properties['pointer-events'], 'none');
      expect(layer.styles?.properties['z-index'], '-2');
    });
  });
}
