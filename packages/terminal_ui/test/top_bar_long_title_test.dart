import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// A title with no words beside it gives way to the actions: it ends in an
/// ellipsis where they begin, and nothing runs over.
void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('a long title gives way to the actions at ${scale}x', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        TermApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: TermTopBar(
              title: const Text('every change since the last release'),
              actions: [
                TermIconButton(
                  glyph: const Text('+'),
                  semanticLabel: 'new',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.textContaining('every change')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(TermIconButton)).left),
      );
    });
  }
}
