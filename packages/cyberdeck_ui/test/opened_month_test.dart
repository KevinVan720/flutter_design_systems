// A month that a date field opens has its whole edge, also where the theme's
// cards are held by their corners alone.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const edge = Color(0xFF00FF7F);
  final theme = CyberdeckThemeData.dark();
  for (final width in [320.0, 220.0]) {
    testWidgets('under a field $width wide', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CyberdeckApp(
          theme: theme.copyWith(
            cardStyle: CyberdeckStyle(
              side: const WidgetStatePropertyAll(BorderSide(color: edge)),
              shape: WidgetStatePropertyAll(
                CyberdeckCutBorder.from(
                  theme.shapeScheme.corners.border(RawCorner.large),
                  line: CyberdeckLineStyle.brackets,
                ),
              ),
            ),
          ),
          home: Align(
            alignment: const Alignment(-0.8, -0.8),
            child: SizedBox(
              width: width,
              child: CyberdeckDatePicker(
                labelText: 'Due date',
                value: DateTime(2026, 11, 20),
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.textContaining('2026').first);
      await tester.pumpAndSettle();
      final month = find.byType(CyberdeckCalendar);
      expect(tester.getSize(month).width, width > 312 ? width : 312);
      expect(
        tester.widget<CyberdeckCalendar>(month).style?.shape?.resolve({}),
        isA<CyberdeckCutBorder>().having(
          (border) => border.line,
          'line',
          theme.lineStyle,
        ),
      );
    });
  }
}
