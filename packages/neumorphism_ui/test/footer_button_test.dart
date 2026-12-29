// The one button in a page's footer: on a phone it takes the page's width, from 600 wide it is as wide as its words, at
// the end of the page's column; whether it asks to be `wide` or not, and also where an app builds it in a `Builder` of
// its own. What is measured is the face that is drawn, not the room it stands in: a key kept to its words at the start
// of a phone's footer, in room as wide as the page. What fills a width, a field or a row of keys, fills the column, and
// 360 of it on a desktop: on a tablet a comment's field was 360 wide too.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

const _body = ValueKey('body');

Future<void> _show(
  WidgetTester tester,
  double width,
  Widget footer, {
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NeumorphicApp(
      home: Directionality(
        textDirection: direction,
        child: NeumorphicScaffold(
          footer: footer,
          body: const SizedBox(key: _body, width: double.infinity, height: 40),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The face of the button that says [words]: what takes the press.
Rect _face(WidgetTester tester, String words) => tester.getRect(
  find
      .ancestor(
        of: find.text(words),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.button == true,
        ),
      )
      .first,
);

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final width in [360.0, 402.0, 640.0, 834.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}', (tester) async {
        for (final (kind, footer) in [
          (
            'a key',
            NeumorphicButton(onPressed: () {}, child: const Text('Save')),
          ),
          (
            'the act',
            NeumorphicButton.filled(
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
          (
            'the act, wide',
            NeumorphicButton.filled(
              wide: true,
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
          (
            'in a Builder',
            Builder(
              builder: (context) => NeumorphicButton.filled(
                onPressed: () {},
                child: const Text('Save'),
              ),
            ),
          ),
        ]) {
          await _show(tester, width, footer, direction: direction);
          final page = tester.getRect(find.byKey(_body));
          final face = _face(tester, 'Save');
          final rtl = direction == TextDirection.rtl;
          expect(
            rtl ? face.left : face.right,
            moreOrLessEquals(rtl ? page.left : page.right, epsilon: .5),
            reason: kind,
          );
          expect(
            face.width,
            width < 600
                ? moreOrLessEquals(page.width, epsilon: .5)
                : lessThan(100),
            reason: kind,
          );
        }
      });
    }
  }

  testWidgets('two that share the footer keep their halves', (tester) async {
    for (final (width, half) in [
      (402.0, 173.0),
      (834.0, 389.0),
      (1440.0, 172.0),
    ]) {
      await _show(
        tester,
        width,
        Row(
          spacing: 16,
          children: [
            for (final words in ['Cancel', 'Save'])
              Expanded(
                child: NeumorphicButton(
                  wide: true,
                  onPressed: () {},
                  child: Text(words),
                ),
              ),
          ],
        ),
      );
      expect(_face(tester, 'Save').width, moreOrLessEquals(half, epsilon: .5));
      expect(
        _face(tester, 'Cancel').width,
        moreOrLessEquals(half, epsilon: .5),
      );
    }
  });

  for (final width in [600.0, 834.0, 1023.0, 1024.0]) {
    testWidgets('a field fills the footer at ${width.round()}', (tester) async {
      await _show(tester, width, const NeumorphicTextField(labelText: 'Note'));
      final page = tester.getRect(find.byKey(_body));
      final field = tester.getRect(find.byType(NeumorphicTextField));
      expect(field.right, moreOrLessEquals(page.right, epsilon: .5));
      expect(
        field.width,
        moreOrLessEquals(width < 1024 ? page.width : 360, epsilon: .5),
      );
    });
  }

  for (final width in [834.0, 1440.0]) {
    testWidgets("a field fills a sheet's footer at ${width.round()}", (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(width, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const NeumorphicApp(
          home: Center(
            child: SizedBox(
              width: 560,
              height: 480,
              child: RawRoutePresentationScope(
                presentation: RawRoutePresentation.sheet,
                child: NeumorphicScaffold(
                  footer: NeumorphicTextField(labelText: 'Note'),
                  body: SizedBox(height: 40),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(NeumorphicTextField)).width, 520);
    });
  }
}
