// With large text in a narrow place a button group's icons keep their size: the
// room beside them gives first.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _icon = ValueKey('icon');

void main() {
  for (final letters in const [1.0, 2.0]) {
    testWidgets('its icons keep their size at $letters in 362', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ComicApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(letters)),
              child: Center(
                child: SizedBox(
                  width: 362,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ComicButtonGroup(
                      semanticLabel: 'Text formatting',
                      items: [
                        for (final name in const [
                          'Bold',
                          'Italic',
                          'Underline',
                        ])
                          ComicButtonGroupItem(
                            name,
                            icon: SizedBox.square(
                              key: name == 'Bold' ? _icon : null,
                              dimension: 18,
                            ),
                            iconOnly: true,
                            onPressed: () {},
                          ),
                        ComicButtonGroupItem(
                          'Clear formatting',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(_icon)).width, greaterThanOrEqualTo(12));
    });
  }
}
