// A progress bar's value for the platform is a plain number in every language:
// Flutter refuses any other.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final language in ['en', 'de', 'fr', 'ar', 'fa']) {
    testWidgets('$language: 70 % is said as a number', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        Fluent2App(
          locale: Locale(language),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: const Center(
            child: Fluent2ProgressBar(value: .7, semanticLabel: 'Storage'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final data = tester
          .getSemantics(find.bySemanticsLabel('Storage'))
          .getSemanticsData();
      expect(data.value, '70%');
      expect((data.minValue, data.maxValue), ('0', '100'));
      semantics.dispose();
    });
  }
}
