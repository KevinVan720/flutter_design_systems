// A style that fills the chosen rows of a list (listTileTheme for
// WidgetState.selected) fills the row of a chosen radio, and not every row
// whose switch or checkbox is on: those are settings, not choices.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

const _fill = Color(0xFF123456), _words = Color(0xFFFEDCBA);

void main() {
  final rows = <String, (Widget, bool)>{
    'a switch': (
      ExpressiveSwitchRow(
        label: const Text('Row'),
        value: true,
        onChanged: (_) {},
      ),
      false,
    ),
    'a checkbox': (
      ExpressiveCheckboxRow(
        label: const Text('Row'),
        value: true,
        onChanged: (_) {},
      ),
      false,
    ),
    'a radio': (
      ExpressiveRadioRow(
        label: const Text('Row'),
        selected: true,
        onPressed: () {},
      ),
      true,
    ),
  };
  for (final MapEntry(key: name, value: (row, fills)) in rows.entries) {
    testWidgets(
      '$name that is on ${fills ? 'is' : 'is not'} filled as a chosen row',
      (tester) async {
        await tester.pumpWidget(
          ExpressiveApp(
            theme: ExpressiveThemeData.baseline().copyWith(
              listTileTheme: ExpressiveComponentThemeData(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? _fill : null,
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? _words : null,
                ),
              ),
            ),
            home: Center(child: row),
          ),
        );
        await tester.pumpAndSettle();
        final words = tester
            .widget<RichText>(
              find.descendant(
                of: find.text('Row'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color;
        expect(words, fills ? _words : isNot(_words));
      },
    );
  }
}
