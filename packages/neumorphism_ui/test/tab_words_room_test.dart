import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

/// A tab's name keeps clear of its bar's ends where the column has room.
void main() {
  setUpAll(neumorphicLoadFonts);
  for (final density in const [
    NeumorphicDensity.standard,
    NeumorphicDensity.compact,
  ]) {
    testWidgets('the names keep 16 from the ends, $density', (t) async {
      await t.pumpWidget(
        NeumorphicApp(
          debugShowCheckedModeBanner: false,
          density: density,
          home: Center(
            child: NeumorphicTabBar(
              onChanged: (_) {},
              tabs: const [Text('Timesheet'), Text('Report')],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final first = t.getRect(find.text('Timesheet'));
      final last = t.getRect(find.text('Report'));
      final middle = t.getCenter(find.byType(NeumorphicTabBar)).dx;
      // Both tabs are as wide as the wider one.
      expect(middle - first.right, greaterThanOrEqualTo(16));
      expect(last.left - middle, greaterThanOrEqualTo(16));
      expect(first.center.dx, closeTo(2 * middle - last.center.dx, 1));
    });
  }
}
