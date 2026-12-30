/// A test a design system runs on its select ([testSelectKeys]).
///
/// ```dart
/// testSelectKeys(
///   app: (home) => PlannerApp(home: home),
///   select: (options, value, onChanged) =>
///       PlannerSelect(options: options, value: value, onChanged: onChanged),
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the arrow keys go on from the value of a [select], however its list
/// was opened: with a click, with Return or with Space. The first Down and Return
/// choose the option after the value, the first Up and Return the one before it.
///
/// A list that a click opened often loses the first key: it lands on the value,
/// and the press looks as if it did nothing.
///
/// [app] makes the design system's app with a home. [select] takes the options,
/// the one that is the value and what is called with the choice.
void testSelectKeys({
  required Widget Function(Widget home) app,
  required Widget Function(
    List<String> options,
    String value,
    ValueChanged<String?> onChanged,
  )
  select,
}) {
  for (final MapEntry(key: way, value: opening) in _ways.entries) {
    for (final (value, key, press, choice) in const [
      ('Pears', LogicalKeyboardKey.arrowDown, 'Down', 'Plums'),
      ('Pears', LogicalKeyboardKey.arrowUp, 'Up', 'Apples'),
    ]) {
      testWidgets(
        "a select's list opened with $way: $press goes from $value to $choice",
        (tester) async {
          String? chosen;
          Widget page() => app(
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: 320,
                  child: select(_options, value, (to) => chosen = to),
                ),
              ),
            ),
          );
          await opening(tester, page);
          await _rest(tester);
          expect(
            find.text(_options.last).hitTestable(),
            findsOneWidget,
            reason: 'The list is open.',
          );
          await tester.sendKeyEvent(key);
          await _rest(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await _rest(tester);
          expect(chosen, choice);
        },
        variant: const TargetPlatformVariant({TargetPlatform.macOS}),
      );
    }
  }
}

const _options = ['Apples', 'Pears', 'Plums', 'Quinces'];

typedef _Opening = Future<void> Function(
  WidgetTester tester,
  ValueGetter<Widget> page,
);

final Map<String, _Opening> _ways = {
  'a click': (tester, page) async {
    final at = await _field(tester, page);
    // Built anew, so that no key was pressed before the click.
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
    await tester.pumpWidget(page());
    await _rest(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: at);
    await mouse.down(at);
    await mouse.up();
    // Where a list opens over its field, the row under the pointer would have
    // the keys.
    await mouse.moveTo(const Offset(790, 590));
  },
  'Return': (tester, page) async {
    await _field(tester, page);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  },
  'Space': (tester, page) async {
    await _field(tester, page);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
  },
};

// Goes to the select with Tab, and tells where its middle is.
Future<Offset> _field(WidgetTester tester, ValueGetter<Widget> page) async {
  await tester.pumpWidget(page());
  await _rest(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await _rest(tester);
  return FocusManager.instance.primaryFocus!.rect.center;
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}
