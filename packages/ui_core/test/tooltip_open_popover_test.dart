// A tooltip on a menu's own key: it goes as the menu opens, also where a screen
// reader pressed the key and no pointer came down, and Escape then closes the
// menu at once.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _key = ValueKey<String>('key');

void main() {
  bool? anchorOpen, surfaceOpen;

  Widget menu() => RawPopover(
    anchorBuilder: (context, anchor) {
      return Builder(
        builder: (context) {
          final open = anchorOpen = RawPopover.isOpenRound(context);
          return RawTooltip(
            semanticsTooltip: 'More',
            hoverDelay: open ? const Duration(days: 1) : Duration.zero,
            animationStyle: open
                ? AnimationStyle.noAnimation
                : const AnimationStyle(duration: Duration(milliseconds: 150)),
            tooltipBuilder: (context, animation) =>
                open ? const SizedBox.shrink() : const Text('tip'),
            child: RawTooltipFocusTrigger(
              child: RawButton(
                key: _key,
                semanticLabel: 'More',
                onPressed: anchor.toggle,
                builder: (context, states, _) =>
                    const SizedBox.square(dimension: 48),
              ),
            ),
          );
        },
      );
    },
    overlayBuilder: (context, info) => Builder(
      builder: (context) {
        surfaceOpen = RawPopover.isOpenRound(context);
        return const Text('Delete');
      },
    ),
  );

  void press(WidgetTester tester) => tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      type: SemanticsAction.tap,
      viewId: tester.view.viewId,
      nodeId: tester.getSemantics(find.byKey(_key)).id,
    ),
  );

  testWidgets('a tip under a resting mouse goes as a press opens the menu', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(Center(child: menu())));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await tester.pumpAndSettle();
    expect(find.text('tip'), findsOne);

    press(tester);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOne);
    expect(find.text('tip'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    semantics.dispose();
  });

  testWidgets("a tip for the keys' focus goes as Enter opens the menu", (
    tester,
  ) async {
    await tester.pumpWidget(harness(Center(child: menu())));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('tip'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOne);
    expect(find.text('tip'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('what is in the anchor hears that the popover is open, what is '
      'in the surface does not', (tester) async {
    await tester.pumpWidget(harness(Center(child: menu())));
    expect(anchorOpen, isFalse);
    await tester.tap(find.byKey(_key));
    await tester.pumpAndSettle();
    expect((anchorOpen, surfaceOpen), (true, false));
    await tester.tap(find.byKey(_key));
    await tester.pumpAndSettle();
    expect(anchorOpen, isFalse);
  });

  testWidgets('a key in the anchor of an outer popover hears that one too', (
    tester,
  ) async {
    late VoidCallback open;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPopover(
            anchorBuilder: (context, anchor) {
              open = anchor.open;
              return menu();
            },
            overlayBuilder: (context, info) => const Text('outer'),
          ),
        ),
      ),
    );
    expect(anchorOpen, isFalse);
    open();
    await tester.pumpAndSettle();
    expect(find.text('outer'), findsOne);
    expect(anchorOpen, isTrue);
  });
}
