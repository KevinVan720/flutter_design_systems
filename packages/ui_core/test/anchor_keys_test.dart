// The keys of what is in a popover's anchor, or in a context menu's region:
// Flutter's menu anchor takes the arrows there, its menu open or not.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late TextEditingController text;
  late FocusNode node;

  setUp(() {
    text = TextEditingController(text: 'one\ntwo');
    node = FocusNode();
  });
  tearDown(() {
    text.dispose();
    node.dispose();
  });

  Widget field() => SizedBox(
    width: 200,
    child: EditableText(
      controller: text,
      focusNode: node,
      maxLines: 2,
      style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
  );

  Widget contextMenu(Widget child) => RawContextMenu(
    menuChildren: [RawMenuEntry(label: 'Cut', onPressed: () {})],
    itemBuilder: (context, entry, level, states) => Text(entry.label),
    surfaceBuilder: (context, info, items) =>
        Column(mainAxisSize: MainAxisSize.min, children: items),
    child: child,
  );

  Widget hoverCard(Widget child) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => const Text('card'),
  );

  final menu = MenuController();
  Widget popover(Widget child) => RawPopover(
    controller: menu,
    trigger: RawPopoverTrigger.manual,
    focusOnOpen: false,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => const Text('surface'),
  );

  for (final (name, area) in [
    ('a context menu', contextMenu),
    ('a hover card', hoverCard),
    ('a popover', popover),
  ]) {
    testWidgets('the arrows move the caret of a field in $name', (
      tester,
    ) async {
      await tester.pumpWidget(harness(Center(child: area(field()))));
      node.requestFocus();
      await tester.pump();
      text.selection = const TextSelection.collapsed(offset: 6);
      Future<int> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pump();
        return text.selection.baseOffset;
      }

      expect(await press(LogicalKeyboardKey.arrowLeft), 5);
      expect(await press(LogicalKeyboardKey.arrowUp), 1);
      expect(await press(LogicalKeyboardKey.arrowRight), 2);
      expect(await press(LogicalKeyboardKey.arrowDown), 6);
      expect(node.hasPrimaryFocus, isTrue);
    }, variant: TargetPlatformVariant.all());

    testWidgets('what is round $name hears the arrows on a button in it', (
      tester,
    ) async {
      final heard = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        harness(
          Center(
            child: Focus(
              canRequestFocus: false,
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent) heard.add(event.logicalKey);
                return KeyEventResult.handled;
              },
              child: area(
                RawButton(
                  focusNode: node,
                  onPressed: () {},
                  builder: (context, states, _) => const Text('button'),
                ),
              ),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(heard, [LogicalKeyboardKey.arrowDown]);
    });
  }

  testWidgets('Escape on the anchor closes the open surface before anything '
      'round it hears it', (tester) async {
    var heard = 0;
    await tester.pumpWidget(
      harness(
        Center(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () => heard++,
            },
            child: popover(field()),
          ),
        ),
      ),
    );
    node.requestFocus();
    menu.open();
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('surface'), findsNothing);
    expect(heard, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, 1, reason: 'shut, the key is the page\'s');
  });
}
