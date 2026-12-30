import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// The figure of a number field stands in the middle of its field, whichever way
/// the app reads: an editable keeps room for its caret at its right edge alone.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the figure is in the middle, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        RetroDesktopApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 240,
                child: RetroDesktopNumberField(value: 24, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final words = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final drawn = words
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 2),
          )
          .map((box) => box.toRect())
          .reduce((a, b) => a.expandToInclude(b));
      final figure = MatrixUtils.transformRect(
        words.getTransformTo(null),
        drawn,
      );
      final field = tester.getRect(
        find
            .ancestor(
              of: find.byType(EditableText),
              matching: find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == 'RetroDesktopReach',
              ),
            )
            .first,
      );
      expect(figure.center.dx, moreOrLessEquals(field.center.dx, epsilon: .3));
    });
  }
}
