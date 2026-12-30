// Where a month's columns are too narrow for the short names of its weekdays,
// each shows the language's own narrow name. In Chinese every short name
// begins with the same sign, so a first letter named all seven days alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  final parts = <String, Widget Function()>{
    'RetroDesktopDatePicker': () => RetroDesktopDatePicker(
      value: DateTime(2026, 11, 20),
      today: DateTime(2026, 11, 20),
      onChanged: (_) {},
    ),
    'RetroDesktopCalendar': () => RetroDesktopCalendar(
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 11, 30),
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final (language, days) in [
      ('zh', ['一', '二', '三', '四', '五', '六', '日']),
      ('en', ['M', 'T', 'W', 'T', 'F', 'S', 'S']),
    ]) {
      testWidgets('$name names seven days at twice the text size, $language', (
        tester,
      ) async {
        await tester.pumpWidget(
          RetroDesktopApp(
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('zh')],
            home: MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              child: Center(child: SizedBox(width: 280, child: part())),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final day in days.toSet()) {
          expect(
            find.text(day),
            findsExactly(days.where((other) => other == day).length),
            reason: day,
          );
        }
      });
    }
  }
}
