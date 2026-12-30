import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const hint = Text('Any day', key: Key('hint'));
  final fields = <String, Widget>{
    'a date picker': ClayDatePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      value: null,
      onChanged: (_) {},
      hint: hint,
    ),
    'a date range picker': ClayDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      value: null,
      onChanged: (_) {},
      hint: hint,
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name shows a hint given as a widget and is named by it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        ClayApp(
          home: Center(child: SizedBox(width: 358, child: field)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Any day'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Any day')), findsWidgets);
      handle.dispose();
    });
  }
}
