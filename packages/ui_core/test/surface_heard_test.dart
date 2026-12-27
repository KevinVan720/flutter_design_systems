// A screen reader comes to what opens from a button and can choose in it: on
// a page, a sheet, a dialog and in an open popover, whatever else is round the
// button.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// What a reader that goes from node to node comes to, in its order.
List<String> _heard(WidgetTester tester) {
  final all = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) all.add(node.label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  final view = tester.binding.renderViews.first;
  visit(view.owner!.semanticsOwner!.rootSemanticsNode!);
  return all;
}

void main() {
  final pressed = <String>[];
  setUp(pressed.clear);

  Widget button(String label, [VoidCallback? onPressed]) => RawButton(
    onPressed: onPressed ?? () => pressed.add(label),
    minimumSize: const Size(100, 40),
    builder: (context, states, _) => Text(label),
  );
  Widget column(List<Widget> children) =>
      Column(mainAxisSize: MainAxisSize.min, children: children);
  Widget popover({bool? blocks}) => RawPopover(
    blockSemantics: blocks,
    anchorBuilder: (context, anchor) => button('open', anchor.toggle),
    overlayBuilder: (context, info) => column([button('One'), button('Two')]),
  );
  Widget select() => RawSelect<String>(
    options: const ['One', 'Two'],
    onChanged: pressed.add,
    presentation: RawSelectPresentation.popover(
      surfaceBuilder: (context, info, menu) =>
          SizedBox(width: 200, height: 100, child: menu.buildList(context)),
    ),
    fieldBuilder: (context, field) => button('open', field.toggle),
    optionBuilder: (context, option, states) =>
        SizedBox(height: 40, child: Text(option)),
  );
  Widget contextMenu(Widget child) => RawContextMenu(
    menuChildren: [
      for (final label in ['One', 'Two'])
        RawMenuEntry(label: label, onPressed: () => pressed.add(label)),
    ],
    itemBuilder: (context, entry, level, states) =>
        SizedBox(height: 40, child: Text(entry.label)),
    surfaceBuilder: (context, info, items) => column(items),
    child: child,
  );
  Widget tooltip(Widget child) => RawTooltip(
    semanticsTooltip: 'tip',
    // Not before the press.
    hoverDelay: const Duration(seconds: 9),
    tooltipBuilder: (context, animation) => const Text('tip'),
    child: child,
  );
  Widget round(RawPopoverTrigger trigger, Widget child) => RawPopover(
    trigger: trigger,
    focusOnOpen: false,
    anchorBuilder: (context, _) => child,
    overlayBuilder: (context, _) => const Text('never'),
  );

  Future<void> choose(WidgetTester tester) async {
    await tester.pumpAndSettle();
    expect(_heard(tester), containsAllInOrder(['One', 'Two']));
    final two = find.semantics.byLabel('Two').evaluate().single;
    semanticsOwner().performAction(two.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(pressed, ['Two']);
  }

  final routes = <String, Route<void> Function(Widget child)>{
    'a bottom sheet': (child) =>
        RawBottomSheetRoute(builder: (context, _) => child),
    'a side sheet': (child) =>
        RawSideSheetRoute(builder: (context, _) => child),
    'a dialog': (child) => RawModalDialogRoute(builder: (context, _) => child),
  };
  for (final MapEntry(key: where, value: route) in routes.entries) {
    testWidgets('on $where: a popover, a select and a context menu, with a '
        'tooltip or not', (tester) async {
      for (final (part, secondary) in [
        (popover(), false),
        (tooltip(popover()), false),
        (select(), false),
        (tooltip(select()), false),
        (contextMenu(button('open', () {})), true),
        (contextMenu(tooltip(button('open', () {}))), true),
      ]) {
        pressed.clear();
        await tester.pumpWidget(harness(const Text('page')));
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        unawaited(
          navigator.push(
            route(SizedBox(height: 400, child: Center(child: part))),
          ),
        );
        await tester.pumpAndSettle();
        final open = find.text('open');
        await tester.tap(
          open,
          buttons: secondary ? kSecondaryButton : kPrimaryButton,
          kind: secondary ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        await choose(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  final around = <String, Widget Function(Widget child)>{
    'nothing': (child) => child,
    'a tooltip': tooltip,
    'a tooltip that is heard with it': (child) =>
        RawTooltipSemantics(child: tooltip(child)),
    'a hover card': (child) => round(RawPopoverTrigger.hover, child),
    'another popover': (child) => round(RawPopoverTrigger.manual, child),
    'a context menu': contextMenu,
  };
  for (final MapEntry(key: name, value: wrap) in around.entries) {
    testWidgets('one that leaves the page in reach, with $name round its '
        'button', (tester) async {
      // In an open popover.
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: RawPopover(
              anchorBuilder: (context, anchor) =>
                  button('Filter', anchor.toggle),
              overlayBuilder: (context, info) =>
                  column([const Text('Title'), wrap(popover())]),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      final node = tester.getSemantics(find.text('open')).id;
      await tester.tap(find.text('open'));
      await choose(tester);
      expect(_heard(tester), contains('Title'));
      expect(tester.getSemantics(find.text('open')).id, node);
      await tester.pumpWidget(const SizedBox());

      // On a page that it does not hide.
      pressed.clear();
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: wrap(popover(blocks: false)),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await choose(tester);
    });
  }
}
