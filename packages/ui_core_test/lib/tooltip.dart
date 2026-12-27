/// Tests a design system runs on its tooltip: it shows under a resting mouse,
/// whatever it holds, and goes when the mouse leaves.
///
/// ```dart
/// testTooltip(
///   app: (home) => PlannerApp(home: home),
///   tooltip: (message, child) =>
///       PlannerTooltip(message: message, child: child),
///   richTooltip: (words, child) =>
///       PlannerTooltip(richMessage: Text(words), child: child),
///   iconButton: (name) => PlannerTooltip(
///     message: name,
///     child: PlannerIconButton(semanticLabel: name, onPressed: () {}),
///   ),
/// );
/// ```
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the design system's tooltip shows its words while a mouse rests
/// on its child, and no longer once the mouse has left.
///
/// [app] makes the design system's app with a home. [tooltip] puts a tooltip
/// with a message round a child, and [richTooltip] one that shows a widget or a
/// span in place of the message; null where the tooltip takes only a message.
/// [iconButton] makes an icon button whose tooltip says the button's own name.
///
/// Flutter's `RawTooltip` shows nothing when its `semanticsTooltip` is an empty
/// string. A tooltip that has nothing to add for a screen reader, a rich one or
/// one that repeats a button's name, has to give it null.
void testTooltip({
  required Widget Function(Widget home) app,
  required Widget Function(String message, Widget child) tooltip,
  Widget Function(String words, Widget child)? richTooltip,
  required Widget Function(String name) iconButton,
}) {
  const child = SizedBox.square(dimension: 48);
  for (final (name, make) in [
    ('a tooltip with a message', () => tooltip(_words, child)),
    if (richTooltip != null)
      ('a tooltip with a rich message', () => richTooltip(_words, child)),
    ("a tooltip with its button's own name", () => iconButton(_words)),
  ]) {
    testWidgets('$name shows while a mouse rests there', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: KeyedSubtree(key: _tipped, child: make()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_shown, findsNothing);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byKey(_tipped)));
      await _wait(tester);
      expect(_shown, findsWidgets, reason: 'The tooltip does not show.');

      await mouse.moveTo(Offset.zero);
      await _wait(tester);
      expect(_shown, findsNothing, reason: 'The tooltip stays.');
    });
  }
}

const _tipped = ValueKey<String>('ui_core_test tipped');
const _words = 'Start a timer';

// As the design system writes them, in capitals too.
final Finder _shown = find.textContaining(
  RegExp(_words, caseSensitive: false),
  findRichText: true,
);

// Longer than any design system waits before a tooltip comes or goes.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
