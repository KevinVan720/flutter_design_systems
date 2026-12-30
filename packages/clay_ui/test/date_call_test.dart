// A day an app writes itself reads as a `ClayDatePicker` shows it, "Oct 2,
// 2026", with `RawWidgetsLocalizations.of(context).formatMediumDate`.
// `MaterialLocalizations`' call of the same name writes "Fri, Oct 2".
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void main() {
  testWidgets("ui_core's date call writes what the date field shows", (
    tester,
  ) async {
    final day = DateTime(2026, 10, 2);
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) =>
            ClayTheme(data: ClayThemeData.clay(Brightness.light), child: app!),
        home: Builder(
          builder: (context) {
            page = context;
            return ClayScreen(
              body: ClayDatePicker(
                labelText: 'Date started',
                value: day,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (_) {},
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ClayDatePicker),
        matching: find.text(
          RawWidgetsLocalizations.of(page).formatMediumDate(day),
        ),
      ),
      findsOneWidget,
    );
  });
}
