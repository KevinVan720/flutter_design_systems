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
}
