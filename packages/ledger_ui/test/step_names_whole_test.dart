// The names of the steps stand under their marks while each word has its room;
// where one would break inside, the step at hand is named alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    double width,
    List<String> names,
  ) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: width,
            child: LedgerStepProgress(
              steps: [for (final name in names) Text(name)],
              currentStep: 0,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const stages = ['Planificación', 'Campo', 'Revisión', 'Entregado'];

  testWidgets('a long word with no room under its mark', (tester) async {
    await show(tester, 320, stages);
    expect(find.textContaining('· PLANIFICACIÓN'), findsOneWidget);
    expect(find.text('CAMPO'), findsNothing);
  });

  testWidgets('the same names with room', (tester) async {
    await show(tester, 800, stages);
    for (final name in stages) {
      expect(find.text(name.toUpperCase()), findsOneWidget, reason: name);
    }
  });

  testWidgets('short names in the narrow part', (tester) async {
    await show(tester, 320, const ['Plan', 'Make', 'Check', 'Ship']);
    expect(find.text('PLAN'), findsOneWidget);
    expect(find.text('SHIP'), findsOneWidget);
  });
}
