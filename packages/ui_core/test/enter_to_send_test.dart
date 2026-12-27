// Enter sends on a computer's keyboard, Shift+Enter starts a line; the other
// way round where the app asks for it, and never on a phone's own keyboard.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late RawMentionsController text;
  var sent = 0;
  setUp(() {
    text = RawMentionsController();
    sent = 0;
    addTearDown(text.dispose);
  });

  Future<void> pump(WidgetTester tester, {bool sendOnEnter = true}) async {
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: RawEnterToSend(
              controller: text,
              onSend: () => sent++,
              sendOnEnter: sendOnEnter,
              child: RawMentions(
                triggers: const [
                  RawMentionTrigger(
                    '@',
                    options: [
                      RawMentionOption('@Ada Lovelace', title: 'Ada Lovelace'),
                    ],
                  ),
                ],
                optionBuilder: (context, option, states) =>
                    SizedBox(height: 30, child: Text(option.title)),
                child: RawTextField(controller: text, maxLines: null),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(RawTextField));
    await tester.enterText(find.byType(RawTextField), 'Running late');
    await tester.pump();
  }

  // Whether Enter with [held] sent.
  Future<bool> enter(WidgetTester tester, [LogicalKeyboardKey? held]) async {
    final before = sent;
    if (held != null) await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    if (held != null) await tester.sendKeyUpEvent(held);
    await tester.pump();
    return sent > before;
  }

  testWidgets('on a computer Enter sends and Shift+Enter does not', (
    tester,
  ) async {
    await pump(tester);
    expect(await enter(tester), isTrue);
    expect(await enter(tester, LogicalKeyboardKey.shiftLeft), isFalse);
    expect(await enter(tester, LogicalKeyboardKey.altLeft), isFalse);
    expect(await enter(tester, LogicalKeyboardKey.metaLeft), isTrue);
    expect(await enter(tester, LogicalKeyboardKey.controlLeft), isTrue);
    expect(sent, 3);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('held down, Enter sends once', (tester) async {
    await pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(sent, 1);
  });

  testWidgets('for long texts only Cmd or Ctrl+Enter sends', (tester) async {
    await pump(tester, sendOnEnter: false);
    expect(await enter(tester), isFalse);
    expect(await enter(tester, LogicalKeyboardKey.metaLeft), isTrue);
    expect(await enter(tester, LogicalKeyboardKey.controlLeft), isTrue);
  });

  testWidgets('on a phone Enter starts a line while its own keyboard is up', (
    tester,
  ) async {
    await pump(tester);
    expect(await enter(tester), isTrue, reason: 'a keyboard plugged in');
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    expect(await enter(tester), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a word being composed keeps Enter', (tester) async {
    await pump(tester);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'にほん',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      ),
    );
    await tester.pump();
    expect(await enter(tester), isFalse);
    expect(await enter(tester, LogicalKeyboardKey.metaLeft), isFalse);
  });

  testWidgets('an open list of names takes Enter first', (tester) async {
    await pump(tester);
    for (final typed in ['Ask @', 'Ask @A', 'Ask @Ad']) {
      tester.testTextInput.enterText(typed);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Ada Lovelace'), findsOneWidget);
    expect(await enter(tester), isFalse);
    await tester.pumpAndSettle();
    expect(text.text, startsWith('Ask @Ada Lovelace'));
    expect(await enter(tester), isTrue);
  });
}
