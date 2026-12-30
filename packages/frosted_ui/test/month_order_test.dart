// A calendar's month and year stand in the order the reader's language writes
// them, also where the app gave Frosted its own names for the months.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

class _Months extends FrostedLocalizationsEn {
  const _Months(this.november);

  final String november;

  @override
  String monthName(int month) => month == 11 ? november : 'M$month';
}

class _Delegate extends LocalizationsDelegate<FrostedLocalizations> {
  const _Delegate(this.november);

  final String november;

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<FrostedLocalizations> load(Locale locale) =>
      SynchronousFuture(_Months(november));
  @override
  bool shouldReload(_Delegate old) => false;
}

void main() {
  for (final (language, november, said) in const [
    ('zh', '11月', '2026年11月'),
    ('de', 'Novembris', 'Novembris 2026'),
    ('en', 'Nov.', 'Nov. 2026'),
    ('zh', null, '2026年11月'),
    ('en', null, 'November 2026'),
  ]) {
    testWidgets('$language, ${november ?? 'no names of the app\'s'}: $said', (
      tester,
    ) async {
      await tester.pumpWidget(
        FrostedApp(
          locale: Locale(language),
          supportedLocales: [Locale(language)],
          localizationsDelegates: [if (november != null) _Delegate(november)],
          home: FrostedCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(said), findsOne);
    });
  }
}
