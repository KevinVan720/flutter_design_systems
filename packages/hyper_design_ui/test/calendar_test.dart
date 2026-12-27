import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

class _Leave extends StatefulWidget {
  const _Leave();

  @override
  State<_Leave> createState() => _LeaveState();
}

class _LeaveState extends State<_Leave> {
  DateTime day = DateTime(2026, 6, 18);

  @override
  Widget build(BuildContext context) => HyperCalendar(
    firstDate: DateTime(2025, 3, 10),
    lastDate: DateTime(2027, 8, 20),
    currentDate: DateTime(2026, 6, 4),
    selectedDate: day,
    onDateChanged: (next) => setState(() => day = next),
  );
}

void main() {
  testWidgets('the name of the month opens wheels for month and year', (
    tester,
  ) async {
    await show(tester, const _Leave());
    final days = tester.getSize(find.byType(HyperCalendar));
    await tester.tap(find.text('June 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(HyperWheelPicker), findsOneWidget);
    expect(find.text('18'), findsNothing);
    expect(tester.getSize(find.byType(HyperCalendar)), days);

    await tester.drag(find.text('June'), const Offset(0, -46));
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);

    await tester.tap(find.text('July 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(HyperWheelPicker), findsNothing);
    await tester.tap(find.text('31'));
    await tester.pumpAndSettle();
    expect(
      tester.state<_LeaveState>(find.byType(_Leave)).day,
      DateTime(2026, 7, 31),
    );
  });

  testWidgets('the wheels stop at the first and the last month', (
    tester,
  ) async {
    await show(tester, const _Leave());
    await tester.tap(find.text('June 2026'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('2026'), const Offset(0, -46));
    await tester.pumpAndSettle();
    expect(find.text('June 2027'), findsOneWidget);
    await tester.fling(find.text('June'), const Offset(0, -300), 3000);
    await tester.pumpAndSettle();
    expect(find.text('August 2027'), findsOneWidget);
  });

  testWidgets('a screen reader hears the month on its button and on the days', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, const _Leave());
    // The days take the focus together, under the month's name.
    expect(
      find.semantics.byLabel('June 2026').evaluate().first,
      isSemantics(
        label: 'June 2026',
        isFocusable: true,
        isButton: false,
        hasExpandedState: false,
      ),
    );
    for (final open in [false, true]) {
      expect(
        tester.getSemantics(find.text('June 2026')),
        isSemantics(
          label: 'June 2026',
          isButton: true,
          hasExpandedState: true,
          isExpanded: open,
        ),
      );
      await tester.tap(find.text('June 2026'));
      await tester.pumpAndSettle();
    }
    handle.dispose();
  });

  testWidgets('a month shows its own days alone', (tester) async {
    await show(tester, const _Leave());
    // June 2026 has one 1 and no 31.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('31'), findsNothing);
  });
}
