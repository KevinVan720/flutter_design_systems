import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final dark in [true, false]) {
    testWidgets('a ${dark ? 'dark' : 'light'} side is drawn in and out '
        'with room for its rows all the way', (tester) async {
      Widget side({required bool collapsed}) => Row(
        children: [
          SizedBox(
            height: 400,
            child: AntSider(
              dark: dark,
              collapsed: collapsed,
              child: AntMenu<int>(
                dark: dark,
                collapsed: collapsed,
                value: 0,
                onChanged: (_) {},
                items: const [
                  AntMenuItem(
                    value: 0,
                    label: 'Everything that is open',
                    icon: AntIcon(AntIcons.homeOutlined),
                    extra: AntBadge(count: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

      await show(tester, side(collapsed: true));
      for (final collapsed in [false, true]) {
        await show(tester, side(collapsed: collapsed));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(AntSider)).width,
          collapsed ? 80 : 200,
        );
      }
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('a message stands in the middle of the page beside the side, '
        '${direction.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext page;
      Future<void> pump({required bool collapsed}) async {
        await tester.pumpWidget(
          AntApp(
            debugShowCheckedModeBanner: false,
            theme: AntThemeData.light(),
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: AntLayout(
              sider: AntSider(collapsed: collapsed, child: const SizedBox()),
              child: Builder(
                builder: (context) {
                  page = context;
                  return const Center(child: Text('The page'));
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump(collapsed: false);
      showAntMessage(
        page,
        const SizedBox(width: 60, child: Text('Moved')),
        semanticLabel: 'Moved',
        persist: true,
      );
      await tester.pumpAndSettle();
      double off() {
        final box = tester.getRect(
          find
              .ancestor(
                of: find.text('Moved'),
                matching: find.byType(AntSurface),
              )
              .first,
        );
        return box.center.dx - tester.getCenter(find.text('The page')).dx;
      }

      expect(off(), moreOrLessEquals(0, epsilon: 0.5));
      await pump(collapsed: true);
      expect(off(), moreOrLessEquals(0, epsilon: 0.5));
    });
  }
}
