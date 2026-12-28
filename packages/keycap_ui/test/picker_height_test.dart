// A key that opens a calendar or a clock is as high as every other control at
// every density.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final density in [
    RawDensity.compact,
    RawDensity.comfortable,
    RawDensity.standard,
  ]) {
    testWidgets('the date and the time key at $density', (tester) async {
      final theme = KeycapThemeData.light(density: density);
      await tester.pumpWidget(
        KeycapApp(
          theme: theme,
          darkTheme: theme,
          home: Center(
            child: SizedBox(
              width: 300,
              child: Column(
                children: [
                  KeycapDatePicker(
                    value: DateTime(2026, 11, 20),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    onChanged: (_) {},
                  ),
                  KeycapTimePicker(
                    value: const RawTimeOfDay(hour: 9, minute: 30),
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final caps = find.byType(AnimatedKeycapCap);
      expect(caps, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(tester.getSize(caps.at(i)).height, theme.controlHeight);
      }
    });
  }
}
