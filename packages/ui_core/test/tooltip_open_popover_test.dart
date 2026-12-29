// A tooltip on a menu's own key: it stays down over the menu, also where a
// screen reader pressed the key and no pointer came down, and Escape then
// closes the menu at once.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _key = ValueKey<String>('key');

void main() {
  Widget tipped(Widget child) => RawTooltipPlacement(
    builder: (context, positionDelegate) => RawTooltip(
      semanticsTooltip: 'More',
      hoverDelay: const Duration(milliseconds: 500),
      positionDelegate: positionDelegate,
      tooltipBuilder: (context, animation) => const Text('tip'),
      child: RawTooltipFocusTrigger(child: child),
    ),
  );

  Widget key(VoidCallback onPressed) => RawButton(
    key: _key,
    semanticLabel: 'More',
    onPressed: onPressed,
    builder: (context, states, _) => const SizedBox.square(dimension: 48),
  );

  Widget menu() => harness(
    Center(
      child: RawPopover(
        anchorBuilder: (context, anchor) => tipped(key(anchor.toggle)),
        overlayBuilder: (context, info) => const Text('Delete'),
      ),
    ),
  );

  Future<TestGesture> hover(WidgetTester tester, Duration rest) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await tester.pump(rest);
    await tester.pump(const Duration(milliseconds: 200));
    return mouse;
  }

  // As a screen reader does, and on the web a click with the semantics on.
  void press(WidgetTester tester) => tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      type: SemanticsAction.tap,
      viewId: tester.view.viewId,
      nodeId: tester.getSemantics(find.byKey(_key)).id,
    ),
  );

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> menuAlone(WidgetTester tester) async {
    await wait(tester);
    expect(find.text('Delete'), findsOne);
    expect(find.text('tip'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester);
    expect(find.text('Delete'), findsNothing);
  }

  testWidgets('a tip under a resting mouse goes as a press opens the menu', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    await hover(tester, const Duration(milliseconds: 500));
    expect(find.text('tip'), findsOne);
    press(tester);
    await menuAlone(tester);
    semantics.dispose();
  });

  testWidgets('a tip on its way does not come over the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    await hover(tester, const Duration(milliseconds: 50));
    expect(find.text('tip'), findsNothing);
    press(tester);
    await menuAlone(tester);
    semantics.dispose();
  });

  testWidgets('a mouse that comes back to the key of an open menu brings no '
      'tip', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    final mouse = await hover(tester, const Duration(milliseconds: 500));
    press(tester);
    await wait(tester);
    await mouse.moveTo(Offset.zero);
    await wait(tester);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await menuAlone(tester);

    // The menu closed, the tip comes again.
    await mouse.moveTo(Offset.zero);
    await wait(tester);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await wait(tester);
    expect(find.text('tip'), findsOne);
    semantics.dispose();
  });

  // What an app opens as a page over the button's: a menu, a dialog, a sheet.
  // It takes no mouse here, so that nothing but its coming hides the tip.
  Widget paged({required bool inBranch}) {
    final page = Builder(
      builder: (context) => Center(
        child: tipped(
          key(() => Navigator.of(context, rootNavigator: true).push(_Over())),
        ),
      ),
    );
    return harness(
      inBranch
          ? RawAdaptiveShell.branches(
              mode: RawNavigationMode.bar,
              destinations: const [
                RawNavigationDestination(
                  label: 'Tasks',
                  icon: Icon(IconData(0xe318)),
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinationBuilder: (context, destination, details) =>
                  Text(destination.label),
              navigationBuilder: (context, details) => const SizedBox(),
              branches: [(_) => page],
            )
          : page,
    );
  }

  for (final inBranch in [false, true]) {
    testWidgets('a tip goes as its button opens a page over it'
        '${inBranch ? ', from a page of a shell' : ''}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(paged(inBranch: inBranch));
      await tester.pumpAndSettle();
      final mouse = await hover(tester, const Duration(milliseconds: 500));
      expect(find.text('tip'), findsOne);
      press(tester);
      await wait(tester);
      expect(find.text('Delete'), findsOne);
      expect(find.text('tip'), findsNothing);

      // Back on the page, it comes again.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await wait(tester);
      await mouse.moveTo(Offset.zero);
      await wait(tester);
      await mouse.moveTo(tester.getCenter(find.byKey(_key)));
      await wait(tester);
      expect(find.text('tip'), findsOne);
      semantics.dispose();
    });
  }

  testWidgets("a tip for the keys' focus goes as Enter opens the menu", (
    tester,
  ) async {
    await tester.pumpWidget(menu());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('tip'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await menuAlone(tester);
  });
}

class _Over extends PopupRoute<void> {
  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildModalBarrier() => const SizedBox.shrink();

  @override
  Widget buildPage(BuildContext context, _, _) =>
      const IgnorePointer(child: Center(child: Text('Delete')));
}
