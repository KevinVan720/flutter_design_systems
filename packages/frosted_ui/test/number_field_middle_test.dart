import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

/// A number field's figure, with its unit beside it, stands in the middle.
void main() {
  setUpAll(frostedLoadFonts);
  for (final value in const [5, 12, 100]) {
    for (final unit in const [null, 'hours']) {
      for (final direction in TextDirection.values) {
        testWidgets(
          '$value ${unit ?? 'alone'} stands in the middle, ${direction.name}',
          (t) async {
            await t.pumpWidget(
              FrostedApp(
                debugShowCheckedModeBanner: false,
                home: Directionality(
                  textDirection: direction,
                  child: Center(
                    child: SizedBox(
                      width: 320,
                      child: FrostedNumberField(
                        labelText: 'Estimate',
                        value: value,
                        max: 999,
                        unit: unit == null ? null : (_) => unit,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            );
            await t.pumpAndSettle();
            var words = t.getRect(find.byType(EditableText));
            if (unit != null) {
              words = words.expandToInclude(t.getRect(find.text(unit)));
            }
            expect(
              words.center.dx,
              closeTo(t.getCenter(find.byType(FrostedNumberField)).dx, 3),
            );
          },
        );
      }
    }
  }
}
