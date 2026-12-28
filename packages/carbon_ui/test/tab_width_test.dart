// From one tab to the next only what stands under them changes.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a tab is as wide chosen as it is not', (tester) async {
    const names = ['Timesheet', 'Report', 'Team'];
    var open = 0;
    await tester.pumpWidget(
      CarbonApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) => CarbonTabBar<int>(
              value: open,
              onChanged: (i) => setState(() => open = i),
              tabs: [
                for (final (i, name) in names.indexed)
                  CarbonSegment(value: i, label: name),
              ],
            ),
          ),
        ),
      ),
    );
    List<double> starts() => [
      for (final name in names) tester.getTopLeft(find.text(name)).dx,
      tester.getSize(find.byType(CarbonTabBar<int>)).width,
    ];
    final before = starts();
    for (final name in ['Report', 'Team', 'Timesheet']) {
      await tester.tap(find.text(name));
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        for (final (i, start) in starts().indexed) {
          expect(start, moreOrLessEquals(before[i], epsilon: .1));
        }
      }
    }
  });
}
