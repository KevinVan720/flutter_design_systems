// A readout's name and its value have one size, with a cell round them and without.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final casing in [true, false]) {
    testWidgets("a readout's name is as large as its value, "
        '${casing ? 'in a cell' : 'without a cell'}', (tester) async {
      final look = CyberdeckThemeData.light();
      await tester.pumpWidget(
        CyberdeckApp(
          theme: look.copyWith(
            effects: look.effects.copyWith(readoutCasing: casing),
          ),
          home: const CyberdeckStatusStrip(
            items: [CyberdeckReadout(label: Text('Items'), value: Text('14'))],
          ),
        ),
      );
      double sizeOf(Pattern words) => tester
          .widget<RichText>(
            find.byWidgetPredicate(
              (part) =>
                  part is RichText && part.text.toPlainText().contains(words),
            ),
          )
          .text
          .style!
          .fontSize!;
      expect(sizeOf(RegExp('items', caseSensitive: false)), sizeOf('14'));
    });
  }
}
