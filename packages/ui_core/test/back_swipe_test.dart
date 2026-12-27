// Android's swipe back with a surface open: it starts with a press at the side
// of the screen, which closes the surface, and the back that follows is that
// press's, not the page's.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  Widget row(
    BuildContext context,
    RawMenuEntry entry,
    RawMenuLevel level,
    Set<WidgetState> states,
  ) => Text(entry.label);
  Widget box(BuildContext context, RawPopoverInfo info, List<Widget> rows) =>
      Column(mainAxisSize: MainAxisSize.min, children: rows);
  final entries = [RawMenuEntry(label: 'inside', onPressed: () {})];
  Widget button(String text, VoidCallback? onPressed) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) => Text(text),
  );
  // A field that gives the focus back on a press beside it, as Material's.
  Widget field(BuildContext context, RawComboboxField field) => TapRegion(
    onTapOutside: (_) => field.focusNode.unfocus(),
    child: plainField(controller: field.controller, focusNode: field.focusNode),
  );
  Widget option(BuildContext context, String option, Set<WidgetState> states) =>
      SizedBox(height: 40, child: Text(option));

  Widget popover({WidgetBuilder? inside}) => RawPopover(
    anchorBuilder: (context, anchor) => button('open', anchor.toggle),
    overlayBuilder: (context, info) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [const Text('inside'), ?inside?.call(context)],
    ),
  );

  final surfaces = <String, Widget>{
    'RawPopover': popover(),
    'RawSelect': RawSelect<String>(
      options: const ['inside'],
      onChanged: (_) {},
      presentation: RawSelectPresentation.popover(
        surfaceBuilder: (context, info, menu) => menu.buildList(context),
      ),
      fieldBuilder: (context, field) => button('open', field.toggle),
      optionBuilder: option,
    ),
    'RawContextMenu': RawContextMenu(
      menuChildren: entries,
      itemBuilder: row,
      surfaceBuilder: box,
      child: const Text('open'),
    ),
    'RawMenuBar': RawMenuBar(
      menus: [RawMenuEntry(label: 'open', children: entries)],
      itemBuilder: row,
      surfaceBuilder: box,
    ),
    'RawSplitButton': RawSplitButton(
      label: 'Save',
      labelWidget: const Text('Save'),
      onPressed: () {},
      actions: [RawSplitAction(label: 'inside', onPressed: () {})],
      buttonBuilder: (context, details) => SizedBox(
        height: 40,
        child: details.labelWidget ?? const Text('open'),
      ),
      itemBuilder: (context, action, states) => Text(action.label),
      surfaceBuilder: box,
    ),
    'RawCombobox': RawCombobox<String>(
      options: const ['inside'],
      fieldBuilder: field,
      optionBuilder: option,
    ),
    'RawCombobox with nothing that fits': RawCombobox<String>(
      options: const ['Bergen'],
      emptyBuilder: (context) => const Text('inside'),
      fieldBuilder: field,
      optionBuilder: option,
    ),
    'RawCombobox as it searches': RawCombobox<String>(
      search: (_) => Completer<List<String>>().future,
      loadingBuilder: (context) => const Text('inside'),
      fieldBuilder: field,
      optionBuilder: option,
    ),
    'RawTagInput': RawTagInput<String>(
      values: const [],
      options: const ['inside'],
      onChanged: (_) {},
      fieldBuilder: field,
      tagBuilder: (context, tag, details) => const SizedBox.shrink(),
      optionBuilder: option,
    ),
  };

  // [child] on an app's second page, or on its [first].
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool first = false,
  }) async {
    final page = Column(
      children: [
        Builder(
          builder: (context) =>
              button('leave', () => unawaited(Navigator.maybePop(context))),
        ),
        SizedBox(width: 300, child: child),
      ],
    );
    await tester.pumpWidget(harness(first ? page : const Text('first page')));
    if (first) return;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        PageRouteBuilder<void>(pageBuilder: (context, _, _) => page),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, [String name = 'RawPopover']) async {
    if (find.byType(EditableText).evaluate().isNotEmpty) {
      await tester.enterText(find.byType(EditableText), 'i');
    } else if (name == 'RawContextMenu') {
      await tester.longPress(find.text('open'));
    } else {
      await tester.tap(find.text('open'));
    }
    await tester.pumpAndSettle();
    expect(find.text('inside'), findsOne);
  }

  // A finger at the side of the screen, which Android takes away as it knows
  // the swipe.
  Future<void> swipeStarts(
    WidgetTester tester, {
    Offset from = const Offset(2, 400),
  }) async {
    final finger = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 20));
    await finger.moveBy(const Offset(9, 0));
    await finger.cancel();
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> swipe(WidgetTester tester) async {
    await swipeStarts(tester);
    await back(tester);
  }

  final isHere = findsOne, isGone = findsNothing;
  Finder page() => find.text('leave');

  for (final MapEntry(key: name, value: surface) in surfaces.entries) {
    testWidgets('$name: a swipe back closes it, and the next one the page', (
      tester,
    ) async {
      await show(tester, surface);
      await open(tester, name);
      await swipe(tester);
      expect(find.text('inside'), isGone);
      expect(page(), isHere);
      await swipe(tester);
      expect(page(), isGone);
    }, variant: android);

    testWidgets('$name: the back button closes it, and then the page', (
      tester,
    ) async {
      await show(tester, surface);
      await open(tester, name);
      await back(tester);
      expect(find.text('inside'), isGone);
      expect(page(), isHere);
      await back(tester);
      expect(page(), isGone);
    }, variant: android);
  }

  testWidgets('on the first page, a swipe back closes it and does not leave '
      'the app', (tester) async {
    final handles = <bool>[];
    var left = 0;
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handles.add(call.arguments as bool);
        }
        if (call.method == 'SystemNavigator.pop') left++;
        return null;
      },
    );
    // An app in front tells Android who takes its backs.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await show(tester, popover(), first: true);
    await open(tester);
    expect(handles.last, isTrue);
    await swipeStarts(tester);
    await tester.pumpAndSettle();
    expect(find.text('inside'), isGone);
    expect(handles.last, isTrue, reason: 'the back is still the app\'s');
    await back(tester);
    expect(left, 0);
    expect(handles.last, isFalse, reason: 'the next one leaves');

    // Given up, the swipe is over with the next press, and Android hears so.
    await open(tester);
    await swipeStarts(tester);
    await tester.pumpAndSettle();
    expect(handles.last, isTrue);
    final finger = await tester.startGesture(const Offset(400, 400));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump();
    expect(handles.last, isFalse);
    await finger.up();
  }, variant: android);

  testWidgets('a swipe that is given up leaves the next one to the page', (
    tester,
  ) async {
    await show(tester, popover());
    await open(tester);
    await swipeStarts(tester);
    await tester.pumpAndSettle();
    expect(find.text('inside'), isGone);
    await swipe(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('a tap on the page\'s own back button closes both', (
    tester,
  ) async {
    await show(tester, popover());
    await open(tester);
    await tester.tap(find.text('leave'));
    await tester.pumpAndSettle();
    expect(page(), isGone);
  }, variant: android);

  testWidgets('a tap beside it holds nothing back', (tester) async {
    await show(tester, popover());
    await open(tester);
    await tester.tapAt(const Offset(2, 400));
    await tester.pump();
    expect(find.text('inside'), isHere, reason: 'on its way out');
    await back(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('a finger that Android takes away in the middle of the screen '
      'was no swipe back', (tester) async {
    await show(tester, popover());
    await open(tester);
    await swipeStarts(tester, from: const Offset(400, 400));
    await back(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('one swipe closes a menu in a popover and the popover: both are '
      'beside it', (tester) async {
    await show(
      tester,
      popover(
        inside: (_) => RawPopover(
          anchorBuilder: (context, anchor) => button('more', anchor.toggle),
          overlayBuilder: (context, info) => const Text('further inside'),
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();
    expect(find.text('further inside'), isHere);
    await swipe(tester);
    expect(find.text('further inside'), isGone);
    expect(find.text('inside'), isGone);
    expect(page(), isHere);
    await swipe(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('another one opened meanwhile, a back closes that one, and the '
      'next one the page', (tester) async {
    final other = MenuController();
    await show(
      tester,
      Column(
        children: [
          popover(),
          RawPopover(
            controller: other,
            anchorBuilder: (context, anchor) => const Text('other'),
            overlayBuilder: (context, info) => const Text('inside the other'),
          ),
        ],
      ),
    );
    await open(tester);
    await swipeStarts(tester);
    other.open();
    await tester.pumpAndSettle();
    await back(tester);
    expect(find.text('inside the other'), isGone);
    expect(page(), isHere);
    await back(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('on iOS, the words that nothing fits hold off a swipe back', (
    tester,
  ) async {
    await show(tester, surfaces['RawCombobox with nothing that fits']!);
    final route = ModalRoute.of(tester.element(page()))!;
    expect(route.popGestureEnabled, isTrue);
    await open(tester);
    expect(route.popGestureEnabled, isFalse);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(route.popGestureEnabled, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('opened again meanwhile, a back closes it', (tester) async {
    final menu = MenuController();
    await show(
      tester,
      RawPopover(
        controller: menu,
        anchorBuilder: (context, anchor) => button('open', anchor.toggle),
        overlayBuilder: (context, info) => const Text('inside'),
      ),
    );
    await open(tester);
    await swipeStarts(tester);
    menu.open();
    await tester.pumpAndSettle();
    expect(find.text('inside'), isHere);
    await back(tester);
    expect(find.text('inside'), isGone);
    expect(page(), isHere);
    await back(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('taken off the page by the press, it still keeps the page', (
    tester,
  ) async {
    final there = ValueNotifier(true);
    addTearDown(there.dispose);
    await show(
      tester,
      ValueListenableBuilder(
        valueListenable: there,
        builder: (context, isThere, _) => isThere
            ? RawPopover(
                anchorBuilder: (context, anchor) =>
                    button('open', anchor.toggle),
                overlayBuilder: (context, info) => const Text('inside'),
              )
            : const Text('gone'),
      ),
    );
    await open(tester);
    final finger = await tester.startGesture(const Offset(2, 400));
    there.value = false;
    await tester.pump();
    await finger.cancel();
    await tester.pump(const Duration(milliseconds: 200));
    await back(tester);
    expect(page(), isHere);
    await swipe(tester);
    expect(page(), isGone);
  }, variant: android);

  testWidgets('a mouse beside it holds nothing back', (tester) async {
    await show(tester, popover());
    await open(tester);
    final mouse = await tester.startGesture(
      const Offset(2, 400),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await back(tester);
    expect(page(), isGone);
    await mouse.up();
  }, variant: android);

  testWidgets(
    'elsewhere no back follows a press: a finger beside it holds nothing back',
    (tester) async {
      await show(tester, popover());
      await open(tester);
      final finger = await tester.startGesture(const Offset(2, 400));
      await tester.pump();
      await back(tester);
      expect(page(), isGone);
      await finger.up();
    },
    variant: TargetPlatformVariant(
      TargetPlatform.values.toSet()..remove(TargetPlatform.android),
    ),
  );
}
