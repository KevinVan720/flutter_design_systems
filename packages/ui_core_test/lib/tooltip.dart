/// Tests a design system runs on its tooltip: it shows under a resting mouse,
/// whatever it holds, and goes when the mouse leaves; round an icon button of
/// the same name it shows for the keyboard's focus too, once, and a screen
/// reader hears the name once.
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
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the design system's tooltip shows its words while a mouse rests
/// on its child, and no longer once the mouse has left; and that an icon button
/// and its tooltip say the button's name once.
///
/// [app] makes the design system's app with a home. [tooltip] puts a tooltip
/// with a message round a child, and [richTooltip] one that shows a widget or a
/// span in place of the message; null where the tooltip takes only a message.
/// [iconButton] makes an icon button whose tooltip says the button's own name.
///
/// Set [iconButtonShowsName] where [iconButton] gives a bare button, one that
/// shows its name by itself. An app may have put a tooltip with the same words
/// round it: that shows one tooltip, not two.
///
/// Flutter's `RawTooltip` shows nothing when its `semanticsTooltip` is an empty
/// string. A rich tooltip that has nothing to add for a screen reader has to
/// give it null. ui_core's `RawTooltipSemantics` round it leaves out a message
/// that repeats the button's name.
void testTooltip({
  required Widget Function(Widget home) app,
  required Widget Function(String message, Widget child) tooltip,
  Widget Function(String words, Widget child)? richTooltip,
  required Widget Function(String name) iconButton,
  bool iconButtonShowsName = false,
}) {
  const child = SizedBox.square(dimension: 48);

  Future<void> show(WidgetTester tester, Widget part) async {
    await tester.pumpWidget(
      app(
        Center(
          child: KeyedSubtree(key: _tipped, child: part),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_shown, findsNothing);
  }

  // A mouse that has come to rest on the part.
  Future<TestGesture> rest(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byKey(_tipped)));
    await _wait(tester);
    return mouse;
  }

  for (final (name, make) in [
    ('a tooltip with a message', () => tooltip(_words, child)),
    if (richTooltip != null)
      ('a tooltip with a rich message', () => richTooltip(_words, child)),
    ("a tooltip with its button's own name", () => iconButton(_words)),
  ]) {
    testWidgets('$name shows while a mouse rests there', (tester) async {
      await show(tester, make());
      final mouse = await rest(tester);
      expect(_shown, findsWidgets, reason: 'The tooltip does not show.');

      await mouse.moveTo(Offset.zero);
      await _wait(tester);
      expect(_shown, findsNothing, reason: 'The tooltip stays.');
    });
  }

  for (final (name, make) in [
    ("a tooltip with its button's own name", () => iconButton(_words)),
    if (iconButtonShowsName)
      (
        'a tooltip round a button that shows the same name',
        () => tooltip(_words, iconButton(_words)),
      ),
  ]) {
    testWidgets('$name shows once', (tester) async {
      // Some draw their words twice, one over the other.
      await show(tester, tooltip(_words, child));
      final mouse = await rest(tester);
      final once = _shown.evaluate().length;
      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      await show(tester, make());
      await mouse.moveTo(tester.getCenter(find.byKey(_tipped)));
      await _wait(tester);
      expect(
        _shown.evaluate().length,
        once,
        reason: 'The name shows more than once.',
      );
    });

    testWidgets("$name shows for the keyboard's focus", (tester) async {
      await show(tester, make());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _wait(tester);
      expect(_shown, findsWidgets, reason: 'The tooltip does not show.');

      FocusManager.instance.primaryFocus?.unfocus();
      await _wait(tester);
      expect(_shown, findsNothing, reason: 'The tooltip stays.');
    });

    testWidgets('$name is heard once', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, make());
      expect(_heard(tester), [
        _words,
      ], reason: 'A screen reader hears a name and then its tooltip.');
      semantics.dispose();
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

// What a screen reader hears on the page: each node's name, then its tooltip.
List<String> _heard(WidgetTester tester) {
  final heard = <String>[];
  bool visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      heard.addAll([
        for (final words in [...data.label.split('\n'), data.tooltip])
          if (words.trim().isNotEmpty) words.trim(),
      ]);
    }
    node.visitChildren(visit);
    return true;
  }

  tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!
      .visitChildren(visit);
  return heard;
}

// Longer than any design system waits before a tooltip comes or goes.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
