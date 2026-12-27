// The two days over a range's calendar stand in the order of the reader's
// language, in English as the look writes a day.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  final start = DateTime(2026, 9, 7);
  final end = DateTime(2026, 9, 18);

  Future<RawWidgetsLocalizations> pump(
    WidgetTester tester,
    Locale locale,
  ) async {
    late RawWidgetsLocalizations words;
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ExpressiveApp(
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            words = RawWidgetsLocalizations.of(context);
            return ExpressiveDateRangePicker(
              start: start,
              end: end,
              onChanged: (_, _) {},
              currentDate: DateTime(2026, 9),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return words;
  }

  testWidgets('in English', (tester) async {
    await pump(tester, const Locale('en', 'US'));
    expect(find.textContaining('7 Sep 2026'), findsWidgets);
    expect(find.textContaining('18 Sep 2026'), findsWidgets);
  });

  for (final locale in const [Locale('ar'), Locale('zh'), Locale('es')]) {
    testWidgets('in $locale', (tester) async {
      final words = await pump(tester, locale);
      expect(find.textContaining(words.formatMediumDate(start)), findsWidgets);
      expect(find.textContaining(words.formatMediumDate(end)), findsWidgets);
    });
  }
}
