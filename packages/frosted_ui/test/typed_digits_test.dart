// An amount takes the reader's own digits and decimal sign and writes them as 0
// to 9 and a point.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

void main() {
  for (final (locale, typed) in [
    (const Locale('ar'), '٤٢٫٥٠'),
    (const Locale('fa'), '۴۲٫۵۰'),
    (const Locale('de'), '42,50'),
    (const Locale('en'), r'$42.50'),
  ]) {
    testWidgets('an amount typed in $locale', (tester) async {
      final heard = <String>[];
      await tester.pumpWidget(
        FrostedApp(
          locale: locale,
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: FrostedScaffold(
            body: FrostedAmountField(labelText: 'Amount', onChanged: heard.add),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), typed);
      expect(heard, ['42.50']);
    });
  }
}
