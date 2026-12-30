import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  testWidgets('a date range picker without a label is named by its '
      'semanticLabel', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      SpectrumApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 420,
            child: SpectrumDateRangePicker(
              value: null,
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              semanticLabel: 'Holiday',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final named = find.semantics.byLabel('Holiday');
    expect(named, findsOne);
    // The two days stand in it, under names of their own.
    expect(
      find.semantics.descendant(
        of: named,
        matching: find.semantics.byLabel('Start Date'),
      ),
      findsAtLeast(1),
    );
    expect(
      find.semantics.descendant(
        of: named,
        matching: find.semantics.byLabel('End Date'),
      ),
      findsAtLeast(1),
    );
    handle.dispose();
  });
}
