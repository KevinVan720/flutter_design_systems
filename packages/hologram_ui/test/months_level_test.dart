// Two months side by side turn from their outer keys: the weeks under them
// stand level, and a key that leads nowhere stays, heard as disabled.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  for (final (name, month) in [
    ('the first months', DateTime(2026, 9)),
    ('months between', DateTime(2026, 11)),
    ('the last months', DateTime(2027)),
  ]) {
    testWidgets('$name: the weekdays stand level', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 800);
      addTearDown(tester.view.reset);
      await pumpHost(
        tester,
        HologramDateRangePicker(
          labelText: 'Stay',
          value: HologramDateRange(
            start: month.add(const Duration(days: 4)),
            end: month.add(const Duration(days: 6)),
          ),
          firstDate: DateTime(2026, 9),
          lastDate: DateTime(2027, 2, 20),
          onChanged: (_) {},
        ),
      );
      await tester.tap(find.byType(HologramDateRangePicker));
      await tester.pumpAndSettle();
      final days = find.text('Mo');
      expect(days, findsNWidgets(2));
      expect(tester.getTopLeft(days.first).dy, tester.getTopLeft(days.last).dy);
      for (final (key, leads) in [
        ('Previous month', month != DateTime(2026, 9)),
        ('Next month', month != DateTime(2027)),
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(key)),
          isSemantics(isButton: true, hasEnabledState: true, isEnabled: leads),
        );
      }
      handle.dispose();
    });
  }
}
