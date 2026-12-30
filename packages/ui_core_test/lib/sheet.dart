/// Tests a design system runs on its sheets: one rises from the foot of a
/// phone's screen, and in a wide window stands in the middle as a dialog.
///
/// ```dart
/// testSheetPlace(
///   app: (home) => PlannerApp(home: home),
///   open: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     builder: builder,
///   ),
///   openAtFoot: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     dialogFrom: null,
///     builder: builder,
///   ),
///   field: (controller, focusNode) =>
///       PlannerField(controller: controller, focusNode: focusNode),
/// );
/// ```
///
/// `testActionSheetPlace` holds the same of a sheet of actions.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

/// Tests where the design system's sheet stands, by what it draws, and that it
/// follows the window.
///
/// [app] makes the design system's app with a home. [open] opens its sheet from
/// a context in that home, as an app does that says nothing of its place, with
/// what the builder makes in it. [openAtFoot] opens the same with
/// `dialogFrom: null`; null where the design has no such choice. [field] is the
/// design system's text field with a controller and a focus node.
///
/// From 600 wide the sheet stands in the middle of the window, under that at its
/// foot. It goes with Escape and with a press beside it, and gives the keyboard's
/// focus back to what opened it. With the reader's wish for less motion it
/// appears where it stands. More than a phone on its side has room for scrolls,
/// and a tap on an iPhone's status bar leads it back to its top.
/// As the window becomes narrower or wider a text field in it keeps its words,
/// its cursor and the keyboard, and a sheet that a finger has dragged half down
/// stands open in the middle.
void testSheetPlace({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, WidgetBuilder builder) open,
  required Widget Function(TextEditingController controller, FocusNode focus)
  field,
  void Function(BuildContext context, WidgetBuilder builder)? openAtFoot,
  String name = 'a sheet',
}) {
  Widget note(BuildContext context) => const Text(_note);

  Future<void> show(
    WidgetTester tester,
    Size window, {
    WidgetBuilder? body,
    FocusNode? opener,
  }) => _show(
    tester,
    app: app,
    open: (context) => open(context, body ?? note),
    window: window,
    opener: opener,
  );

  _testPlace(
    name,
    app: app,
    open: (context) => open(context, note),
    openAtFoot: openAtFoot == null
        ? null
        : (context) => openAtFoot(context, note),
  );

  testWidgets(
    '$name goes with Escape and with a press beside it, and the focus '
    'goes back',
    (tester) async {
      final opener = FocusNode(debugLabel: 'opener');
      addTearDown(opener.dispose);
      for (final window in [_phone, const Size(1440, 900)]) {
        final beside = window == _phone
            ? const Offset(200, 20)
            : Offset(20, window.height / 2);
        for (final press in [false, true]) {
          await show(tester, window, opener: opener);
          expect(find.text(_note), findsOneWidget);
          expect(opener.hasPrimaryFocus, isFalse);
          if (press) {
            await tester.tapAt(beside);
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          }
          await tester.pumpAndSettle();
          final how = '${press ? 'a press beside it' : 'Escape'} at $window';
          expect(find.text(_note), findsNothing, reason: how);
          expect(opener.hasPrimaryFocus, isTrue, reason: how);
        }
      }
    },
  );

  testWidgets('$name in the middle appears where it stands with less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(
          disableAnimations: true,
          reduceMotion: true,
        );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    const window = Size(1024, 800);
    await show(tester, window);
    final rest = await _drawn(tester);
    _inMiddle(rest, window);
    await _show(tester, app: app, open: (_) {}, window: window);
    open(tester.element(find.byKey(_page)), note);
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.text(_note).evaluate().isEmpty) continue;
      final sheet = await _drawn(tester, orNull: true);
      if (sheet.isEmpty) continue;
      expect(sheet.center, offsetMoreOrLessEquals(rest.center, epsilon: 2));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('$name longer than a phone on its side scrolls', (tester) async {
    const window = Size(844, 390);
    tester.view
      ..padding = const FakeViewPadding(left: 47, right: 47, bottom: 21)
      ..viewPadding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await show(
      tester,
      window,
      body: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 30; i++)
            SizedBox(height: 40, child: Text('Line $i')),
        ],
      ),
    );
    final sheet = await _drawn(tester);
    expect(sheet.top, greaterThanOrEqualTo(0));
    expect(sheet.bottom, lessThanOrEqualTo(window.height));
    final last = find.text('Line 30');
    for (var i = 0; i < 30 && last.hitTestable().evaluate().isEmpty; i++) {
      await tester.dragFrom(window.center(Offset.zero), const Offset(0, -120));
      await tester.pumpAndSettle();
    }
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("a tap on an iPhone's status bar leads what $name holds to its "
      'top', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 48)
      ..viewPadding = const FakeViewPadding(top: 48);
    await show(
      tester,
      _phone,
      body: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 40; i++)
            SizedBox(height: 40, child: Text('Line $i')),
        ],
      ),
    );
    final list = Scrollable.of(
      tester.element(find.text('Line 1')),
      axis: Axis.vertical,
    ).position;
    list.jumpTo(200);
    await tester.pump();
    tester.simulateStatusBarTap();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(list.pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a text field in $name keeps its words, its cursor and the '
      "keyboard as the window's width changes", (tester) async {
    final controller = TextEditingController(), focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await show(tester, _phone, body: (context) => field(controller, focus));
    await tester.showKeyboard(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Leave it at the door');
    controller.selection = const TextSelection.collapsed(offset: 5);
    await tester.pumpAndSettle();
    final line = tester.state(find.byType(EditableText));
    for (final window in const [Size(1024, 874), _phone, Size(700, 900)]) {
      tester.view.physicalSize = window;
      await tester.pumpAndSettle();
      final now = 'in a window ${window.width.round()} wide';
      expect(tester.state(find.byType(EditableText)), same(line), reason: now);
      expect(focus.hasPrimaryFocus, isTrue, reason: now);
      expect(controller.text, 'Leave it at the door', reason: now);
      expect(controller.selection.baseOffset, 5, reason: now);
      expect(tester.testTextInput.isVisible, isTrue, reason: now);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('$name dragged half down stands open as the window grows wide', (
    tester,
  ) async {
    await show(
      tester,
      _phone,
      body: (_) => const SizedBox(height: 240, child: Text(_note)),
    );
    final sheet = await _drawn(tester);
    final finger = await tester.startGesture(
      sheet.topCenter + const Offset(0, 12),
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, sheet.height * .05));
      await tester.pump(const Duration(milliseconds: 16));
    }
    const window = Size(1024, 874);
    tester.view.physicalSize = window;
    await tester.pumpAndSettle();
    _inMiddle(await _drawn(tester), window);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text(_note), findsOneWidget);
    _inMiddle(await _drawn(tester), window);
  });
}

/// Tests that the design system's sheet of actions stands where its sheet does:
/// from 600 wide in the middle of the window, under that at its foot.
///
/// [app] makes the design system's app with a home. [open] opens its action
/// sheet from a context in that home, as an app does that says nothing of its
/// place, with a title and an action for each of the rows. [openAtFoot] opens
/// the same with `dialogFrom: null`.
///
/// ```dart
/// testActionSheetPlace(
///   app: (home) => PlannerApp(home: home),
///   open: (context, rows) => showPlannerActionSheet(
///     context: context,
///     title: const Text('Move to'),
///     actions: [
///       for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
///     ],
///   ),
/// );
/// ```
void testActionSheetPlace({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, List<String> rows) open,
  void Function(BuildContext context, List<String> rows)? openAtFoot,
}) => _testPlace(
  'an action sheet',
  app: app,
  open: (context) => open(context, _rows),
  openAtFoot: openAtFoot == null
      ? null
      : (context) => openAtFoot(context, _rows),
);

void _testPlace(
  String name, {
  required Widget Function(Widget home) app,
  required void Function(BuildContext context) open,
  required void Function(BuildContext context)? openAtFoot,
}) => testWidgets('$name stands in the middle of a wide window, at the foot of '
    'a narrow one', (tester) async {
  for (final window in _wide) {
    await _show(tester, app: app, open: open, window: window);
    _inMiddle(await _drawn(tester), window);
  }
  for (final window in _narrow) {
    await _show(tester, app: app, open: open, window: window);
    _atFoot(await _drawn(tester), window);
  }
  if (openAtFoot != null) {
    const window = Size(1440, 900);
    await _show(tester, app: app, open: openAtFoot, window: window);
    _atFoot(await _drawn(tester), window);
  }
});

Future<void> _show(
  WidgetTester tester, {
  required Widget Function(Widget home) app,
  required void Function(BuildContext context) open,
  required Size window,
  FocusNode? opener,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  _pageColor = ValueNotifier(const Color(0xFFFFFFFF));
  addTearDown(_pageColor.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _window,
      child: KeyedSubtree(
        key: UniqueKey(),
        child: app(
          Focus(
            focusNode: opener,
            child: ValueListenableBuilder(
              valueListenable: _pageColor,
              builder: (context, color, _) => ColoredBox(
                key: _page,
                color: color,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (opener != null) {
    opener.requestFocus();
    await tester.pump();
  }
  open(tester.element(find.byKey(_page)));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void _inMiddle(Rect sheet, Size window) {
  expect(
    sheet.center,
    offsetMoreOrLessEquals(window.center(Offset.zero), epsilon: 5),
    reason: 'It stands at $sheet in a window of $window.',
  );
  expect(sheet.left, greaterThanOrEqualTo(12), reason: '$window');
  expect(sheet.top, greaterThanOrEqualTo(12), reason: '$window');
}

void _atFoot(Rect sheet, Size window) {
  expect(
    sheet.bottom,
    greaterThan(window.height - 48),
    reason: 'It stands at $sheet in a window of $window.',
  );
  expect(sheet.top, greaterThan(window.height * .3), reason: '$window');
}

// The sheet without its shadow and its glow: what hides the page. The page is
// drawn white and black; behind the barrier it changes, and under the sheet it
// doesn't, or far less where the sheet is glass.
Future<Rect> _drawn(WidgetTester tester, {bool orNull = false}) async {
  final (white, width, height) = await _picture(tester);
  _pageColor.value = const Color(0xFF000000);
  await tester.pump();
  final (black, _, _) = await _picture(tester);
  _pageColor.value = const Color(0xFFFFFFFF);
  await tester.pump();
  int change(int x, int y) {
    final at = (y * width + x) * 4;
    var sum = 0;
    for (var i = 0; i < 3; i++) {
      sum += (white.getUint8(at + i) - black.getUint8(at + i)).abs();
    }
    return sum;
  }

  // A barrier may be drawn in dots: its share is the most in the corner.
  var barrier = 0;
  for (var y = 0; y < _least; y++) {
    for (var x = 0; x < _least; x++) {
      barrier = math.max(barrier, change(x, y));
    }
  }
  // How far a square of hidden pixels goes up and to the left from each one.
  var over = List.filled(width + 1, 0);
  Rect? sheet;
  for (var y = 0; y < height; y++) {
    final row = List.filled(width + 1, 0);
    for (var x = 0; x < width; x++) {
      if (change(x, y) * 2 > barrier) continue;
      final int side = 1 + math.min(over[x], math.min(over[x + 1], row[x]));
      row[x + 1] = side;
      if (side < _least) continue;
      final square =
          Offset(x + 1.0 - _least, y + 1.0 - _least) &
          const Size.square(_least + 0.0);
      sheet = sheet?.expandToInclude(square) ?? square;
    }
    over = row;
  }
  if (sheet == null) {
    if (!orNull) fail('No sheet is drawn.');
    return Rect.zero;
  }
  // A key of glass beside the panel, such as Cancel, belongs to the sheet.
  for (final key in find.byType(RawButton).evaluate()) {
    final box = key.renderObject! as RenderBox;
    sheet = sheet!.expandToInclude(box.localToGlobal(Offset.zero) & box.size);
  }
  return sheet!;
}

Future<(ByteData, int, int)> _picture(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(_window))
          .toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      final size = (image.width, image.height);
      image.dispose();
      return (bytes, size.$1, size.$2);
    }))!;

// A mark, a dot of the barrier or a glint is smaller than this, and no sheet.
const _least = 24;
late ValueNotifier<Color> _pageColor;
const _window = ValueKey<String>('ui_core_test window');
const _page = ValueKey<String>('ui_core_test page');
const _note = 'Leave the parcel at the side door.';
const _rows = ['Rename', 'Duplicate', 'Archive'];
const _phone = Size(402, 874);
const _narrow = [_phone, Size(599, 900)];
const _wide = [
  Size(600, 800),
  Size(834, 1194),
  Size(1024, 1300),
  Size(1440, 900),
  Size(2560, 1300),
];
