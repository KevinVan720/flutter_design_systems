// A date's boxes take the reader's own digits and write them as 0 to 9.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

void main() {
  testWidgets("a date's boxes take Arabic digits", (tester) async {
    final heard = <String>[];
    await tester.pumpWidget(
      CivicApp(
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Center(
          child: CivicDateInput(
            dayLabel: 'Day',
            monthLabel: 'Month',
            yearLabel: 'Year',
            onChanged: (part, value) => heard.add('${part.name} $value'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final parts = CivicDateInput.partsOf(
      RawWidgetsLocalizations.forLocale(const Locale('ar')),
    );
    final boxes = find.byType(EditableText);
    await tester.enterText(boxes.at(parts.indexOf(CivicDatePart.day)), '٢٧');
    await tester.enterText(
      boxes.at(parts.indexOf(CivicDatePart.year)),
      '١٩-٨٧',
    );
    await tester.enterText(boxes.at(parts.indexOf(CivicDatePart.month)), '3');
    expect(heard, ['day 27', 'year 1987', 'month 3']);
  });
}
