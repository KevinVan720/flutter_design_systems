// A menu bar draws the widgets its menus and items are given as their labels,
// and a screen reader hears the names beside them.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import 'support/plain_page.dart';

const _face = Key('face');

void main() {
  testWidgets('a menu bar draws the widgets it is given', (tester) async {
    final semantics = tester.ensureSemantics();
    var pressed = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: studioPages,
        debugShowCheckedModeBanner: false,
        builder: (context, app) => StudioHost(child: app!),
        home: Align(
          alignment: Alignment.topLeft,
          child: StudioMenuBar(
            menus: [
              StudioMenuBarMenu(
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text('Clip')],
                ),
                [
                  StudioMenuItem(
                    label: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(key: _face, dimension: 12),
                        Text('Ada Lovelace'),
                      ],
                    ),
                    semanticLabel: 'Ada',
                    onPressed: () => pressed++,
                  ),
                ],
                semanticLabel: 'Clip',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clip'));
    await tester.pumpAndSettle();
    expect(find.byKey(_face), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Ada Lovelace')).getSemanticsData().label,
      'Ada',
    );
    await tester.tap(find.text('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(pressed, 1);
    semantics.dispose();
  });
}
