// What stands between a typed date's parts is given out without the mark of
// direction Arabic writes before it: in a browser some text styles lost the
// slash with the mark.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final language in ['ar', 'he', 'fa', 'en']) {
    testWidgets('a date in $language: its separators alone', (tester) async {
      final given = <String>[];
      await tester.pumpWidget(
        Localizations(
          locale: Locale(language),
          delegates: const [
            RawWidgetsLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: MediaQuery(
            data: const MediaQueryData(),
            child: Directionality(
              textDirection: language == 'en'
                  ? TextDirection.ltr
                  : TextDirection.rtl,
              child: Center(
                child: RawDateField(
                  value: DateTime(2026, 11, 20),
                  onChanged: (_) {},
                  literalBuilder: (context, text) {
                    given.add(text);
                    return Text(text);
                  },
                  segmentBuilder: (context, details) => Text(details.text),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(given, isNotEmpty);
      for (final text in given) {
        expect(text, matches(RegExp(r'^[/.\- ]+$')), reason: '${text.runes}');
      }
    });
  }
}
