// The weekday over a month's column is the language's own narrow name. In
// Chinese every short name begins with the same sign, so a first letter named
// all seven days alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

Future<void> _show(WidgetTester tester, Locale locale, Widget child) =>
    tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff000000),
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => ExpressiveHost(
          theme: ExpressiveThemeData.baseline(Brightness.light),
          brightness: Brightness.light,
          child: child!,
        ),
        home: Center(child: SizedBox(width: 360, child: child)),
      ),
    );

void main() {
  setUpAll(expressiveLoadFonts);

  final parts = <String, Widget Function()>{
    'ExpressiveCalendar': () => ExpressiveCalendar(
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 11, 30),
      currentDate: DateTime(2026, 11, 20),
      onChanged: (_) {},
    ),
    'ExpressiveDatePicker': () => ExpressiveDatePicker(
      initialMonth: DateTime(2026, 11),
      currentDate: DateTime(2026, 11, 20),
      showHeader: false,
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name names the days in Chinese', (tester) async {
      await _show(tester, const Locale('zh'), part());
      await tester.pumpAndSettle();
      for (final day in '一二三四五六日'.split('')) {
        expect(find.text(day), findsOne, reason: day);
      }
      expect(find.text('周'), findsNothing);
    });

    testWidgets('$name names the days in English', (tester) async {
      await _show(tester, const Locale('en'), part());
      await tester.pumpAndSettle();
      expect(find.text('S'), findsExactly(2));
      expect(find.text('T'), findsExactly(2));
      for (final day in ['M', 'W', 'F']) {
        expect(find.text(day), findsOne, reason: day);
      }
    });
  }
}
