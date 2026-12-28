import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  testWidgets('a toggle group sets its words as its style says', (
    tester,
  ) async {
    Future<double> size(FrostedStyle? style) async {
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          brightness: Brightness.light,
          home: Center(
            child: FrostedToggleGroup<int>(
              semanticLabel: 'Cover',
              style: style,
              selected: const {7},
              onSelectionChanged: (_) {},
              segments: const [
                FrostedButtonSegment(7, Text('Plate 7')),
                FrostedButtonSegment(8, Text('Plate 8')),
              ],
            ),
          ),
        ),
      );
      final sizes = {
        for (final words in ['Plate 7', 'Plate 8'])
          tester
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: find.text(words),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .fontSize!,
      };
      return sizes.single;
    }

    expect(await size(null), 12);
    expect(
      await size(
        const FrostedStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
        ),
      ),
      14,
    );
  });
}
