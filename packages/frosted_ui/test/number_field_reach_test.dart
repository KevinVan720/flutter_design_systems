import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

/// A number field's figure is as wide as its digits, and the field all of the
/// room between its two buttons: for a finger, and for a screen reader.
void main() {
  setUpAll(frostedLoadFonts);
  for (final value in const [0, 12500]) {
    for (final unit in const [null, 'hours']) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets(
          '$value ${unit ?? 'alone'} takes a tap across its box, text $scale',
          (t) async {
            t.view.physicalSize = const Size(390, 600);
            t.view.devicePixelRatio = 1;
            addTearDown(t.view.reset);
            final semantics = t.ensureSemantics();
            await t.pumpWidget(
              FrostedApp(
                debugShowCheckedModeBanner: false,
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: Center(
                      child: SizedBox(
                        width: 320,
                        child: FrostedNumberField(
                          labelText: 'the budget',
                          value: value,
                          unit: unit == null ? null : (_) => unit,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await t.pumpAndSettle();
            final field = t.getRect(find.byType(FrostedAmountField));
            expect(field.width, greaterThan(100));

            final node = find.semantics
                .byPredicate((node) => node.flagsCollection.isTextField)
                .evaluate()
                .single;
            // Alone, the figure joins the stepper's node, which reaches to the
            // rounds, 12 off the box; with a unit the box is its own node.
            final gap = unit == null ? 12.0 : 0.0;
            expect(
              _boxOf(node),
              rectMoreOrLessEquals(
                Rect.fromLTRB(
                  field.left - gap,
                  field.top,
                  field.right + gap,
                  field.bottom,
                ),
                epsilon: .01,
              ),
            );

            final entry = t.state<EditableTextState>(find.byType(EditableText));
            for (final at in [
              field.topLeft + const Offset(3, 3),
              field.centerLeft + const Offset(3, 0),
              field.centerRight - const Offset(3, 0),
              field.bottomRight - const Offset(3, 3),
            ]) {
              await t.tapAt(at);
              await t.pumpAndSettle();
              expect(entry.widget.focusNode.hasFocus, isTrue, reason: '$at');
              entry.widget.focusNode.unfocus();
              await t.pumpAndSettle();
            }
            semantics.dispose();
          },
        );
      }
    }
  }
}

/// The box of [node] on the screen.
Rect _boxOf(SemanticsNode node) {
  var box = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final transform?) {
      box = MatrixUtils.transformRect(transform, box);
    }
  }
  return box;
}
