import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

/// A long figure in a narrow number field gets smaller until it is whole.
void main() {
  setUpAll(frostedLoadFonts);
  for (final value in const [1200, 12500]) {
    for (final unit in const [null, 'hours']) {
      for (final money in const [false, true]) {
        for (final scale in const [1.0, 2.0]) {
          testWidgets(
            '$value${money ? ' in money' : ''} ${unit ?? 'alone'} is whole, text $scale',
            (t) async {
              await t.pumpWidget(
                FrostedApp(
                  debugShowCheckedModeBanner: false,
                  home: Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.linear(scale)),
                      child: Center(
                        child: SizedBox(
                          width: 300,
                          child: FrostedNumberField(
                            labelText: 'Estimate',
                            value: value,
                            money: money,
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
              // The figure's line has all the room its text takes.
              final figure = t
                  .state<EditableTextState>(find.byType(EditableText))
                  .renderEditable;
              expect(figure.maxScrollExtent, 0);
              // As drawn, it stands between the rounds and clear of its unit.
              final drawn = t.getRect(find.byType(EditableText));
              expect(
                drawn.left,
                greaterThan(t.getRect(find.byIcon(FrostedGlyphs.remove)).right),
              );
              final end = t.getRect(find.byIcon(FrostedGlyphs.add)).left;
              if (unit == null) {
                expect(drawn.right, lessThan(end));
              } else {
                final words = t.getRect(find.text(unit));
                expect(drawn.right, lessThanOrEqualTo(words.left));
                expect(words.right, lessThan(end));
              }
              expect(t.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
