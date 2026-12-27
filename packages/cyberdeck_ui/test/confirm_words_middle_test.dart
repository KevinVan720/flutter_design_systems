// The words of the slide and of the button that is held stand where a button's
// do: with their capitals on the middle.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCapCenter;

void main() {
  setUpAll(cyberdeckLoadFonts);

  testWidgets('slide and hold to confirm: words as in a button', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CyberdeckButton(onPressed: () {}, child: const Text('Archive')),
              CyberdeckSlideToConfirm(label: 'Archive', onConfirm: () {}),
              CyberdeckHoldToConfirm(label: 'Archive', onConfirm: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // How far the line stands off the middle of its room.
    double off(Type part) {
      final words = find
          .descendant(
            of: find.byType(part),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is RichText &&
                  widget.text.toPlainText().toLowerCase() == 'archive',
            ),
          )
          .last;
      final room = find.ancestor(
        of: words,
        matching: find.byType(RawCapCenter),
      );
      expect(room, findsOneWidget, reason: '$part');
      return tester.getCenter(words).dy - tester.getCenter(room).dy;
    }

    final button = off(CyberdeckButton);
    expect(button, isNot(0));
    expect(
      off(CyberdeckSlideToConfirm),
      moreOrLessEquals(button, epsilon: .01),
    );
    expect(off(CyberdeckHoldToConfirm), moreOrLessEquals(button, epsilon: .01));
  });
}
