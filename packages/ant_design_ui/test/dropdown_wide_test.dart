// A dropdown opens at a control wider than a list gets: it threw.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in const [120.0, 360.0, 600.0]) {
    testWidgets('a list under a control ${width.round()} wide', (tester) async {
      await tester.pumpWidget(
        AntApp(
          home: Center(
            child: SizedBox(
              width: width,
              child: AntDropdown(
                items: [AntDropdownItem(label: 'Copy', onPressed: () {})],
                builder: (context, anchor) => AntButton(
                  onPressed: anchor.toggle,
                  child: const Text('More'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Copy'), findsOneWidget);
      final list = tester.getSize(
        find
            .ancestor(
              of: find.text('Copy'),
              matching: find.byType(IntrinsicWidth),
            )
            .first,
      );
      expect(list.width, moreOrLessEquals(width.clamp(0, 360), epsilon: 2));
    });
  }
}
