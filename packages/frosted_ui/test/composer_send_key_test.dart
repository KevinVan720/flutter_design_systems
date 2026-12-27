// A composer the keyboard sends: Enter hands the text to onSend as the send
// seat does, or only ⌘Enter and Ctrl+Enter where sendOnEnter is false; a word
// still being composed stays with the input method.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;

Future<void> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          FrostedHost(brightness: Brightness.light, child: page!),
      home: Padding(
        padding: const EdgeInsets.all(20),
        child: Align(alignment: Alignment.bottomCenter, child: child),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _chord(WidgetTester t, LogicalKeyboardKey modifier) async {
  await t.sendKeyDownEvent(modifier);
  await t.sendKeyEvent(LogicalKeyboardKey.enter);
  await t.sendKeyUpEvent(modifier);
  await t.pump();
}

void main() {
  testWidgets('Enter sends; for long texts it starts a line', (t) async {
    final sent = <String>[];
    await _pump(t, FrostedComposer(hintText: 'Reply', onSend: sent.add));
    await t.enterText(find.byType(RawTextField), 'Running late');
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(sent, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(sent, ['Running late']);

    await _pump(
      t,
      FrostedComposer(hintText: 'Reply', onSend: sent.add, sendOnEnter: false),
    );
    await t.enterText(find.byType(RawTextField), 'A long text');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(sent, hasLength(1));
  });

  for (final modifier in [
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.controlLeft,
  ]) {
    testWidgets('${modifier.keyLabel}+Enter sends', (t) async {
      final sent = <String>[];
      await _pump(t, FrostedComposer(hintText: 'Reply', onSend: sent.add));
      await t.enterText(find.byType(RawTextField), '  Running late  ');
      await t.pump();
      await _chord(t, modifier);
      expect(sent, ['Running late']);
      expect(find.text('Running late'), findsNothing);
    });
  }

  testWidgets('a word being composed stays with the input method', (t) async {
    final sent = <String>[];
    final text = TextEditingController();
    addTearDown(text.dispose);
    await _pump(
      t,
      FrostedComposer(controller: text, hintText: 'Reply', onSend: sent.add),
    );
    await t.showKeyboard(find.byType(RawTextField));
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'にほん',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      ),
    );
    await t.pump();
    await _chord(t, LogicalKeyboardKey.metaLeft);
    expect(sent, isEmpty);
    expect(text.text, 'にほん');
  });

  testWidgets('a disabled or busy composer sends nothing', (t) async {
    final sent = <String>[];
    final text = TextEditingController(text: 'Running late');
    addTearDown(text.dispose);
    await _pump(
      t,
      FrostedComposer(
        controller: text,
        busy: true,
        onStop: () {},
        onSend: sent.add,
      ),
    );
    await t.tap(find.byType(RawTextField));
    await t.pump();
    await _chord(t, LogicalKeyboardKey.metaLeft);
    expect(sent, isEmpty);
    expect(text.text, 'Running late');
  });
}
