// A date field low on a phone opens its calendar where the whole month fits:
// the calendar stands above the field rather than running off the screen's
// foot, from a field 300 to 600 px down a 390 x 844 phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _app(Widget page) => WidgetsApp(
  color: const Color(0xFF000000),
  debugShowCheckedModeBanner: false,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    Fluent2Localizations.delegate,
  ],
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, _, _) => page,
  ),
);

void main() {
  testWidgets('in a low window a date with a time keeps its buttons in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 250, 500, 0),
          child: Align(
            alignment: Alignment.topLeft,
            child: Fluent2DateTimePicker(
              semanticLabel: 'Call at',
              value: DateTime(2026, 11, 20, 9),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Fluent2IconButton));
    await tester.pumpAndSettle();
    expect(find.text('OK').hitTestable(), findsOneWidget);
    expect(tester.getRect(find.text('OK')).bottom, lessThan(620));
  });

  final pickers = <String, Widget>{
    'date': Fluent2DatePicker(
      semanticLabel: 'Due date',
      value: DateTime(2026, 11, 20),
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: kind, value: picker) in pickers.entries) {
    for (final above in [300.0, 350.0, 400.0, 450.0, 500.0, 550.0, 600.0]) {
      testWidgets(
        "a $kind field ${above.round()} down: its calendar stays on a phone's "
        'screen',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SizedBox(height: above),
                    picker,
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          // The field: the foot of the picker, under its label.
          final field = tester.getRect(find.byWidget(picker));
          await tester.tapAt(field.bottomCenter - const Offset(0, 16));
          await tester.pumpAndSettle();
          final calendar = tester.getRect(find.byType(Fluent2Calendar).last);
          expect(calendar.top, greaterThanOrEqualTo(0));
          expect(
            calendar.bottom,
            lessThanOrEqualTo(844),
            reason: 'the calendar ran off the foot: $calendar',
          );
        },
      );
    }
  }
}
