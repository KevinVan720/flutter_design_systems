// The value of a dial stands clear of the figures round it.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  setUpAll(polariscopeLoadFonts);

  for (final value in [21.0, 20.5]) {
    testWidgets('the value of a dial stands clear of its figures, $value', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeDialPicker(
            value: value,
            min: 10,
            max: 30,
            step: 0.5,
            semanticLabel: 'Warmth',
            format: (value, _) =>
                '${value == value.roundToDouble() ? value.round() : value} °C',
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final words = find.descendant(
        of: find.byType(PolariscopeDialPicker),
        matching: find.byType(Text),
      );
      final boxes = [
        for (final word in words.evaluate())
          tester.getRect(find.byWidget(word.widget)),
      ]..sort((a, b) => a.height.compareTo(b.height));
      final big = boxes.removeLast();
      expect(boxes, hasLength(5));
      for (final box in boxes) {
        expect(big.overlaps(box), isFalse, reason: '$big over $box');
      }
    });
  }
}
