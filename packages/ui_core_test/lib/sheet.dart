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
library;

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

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
/// appears where it stands. More than a phone on its side has room for scrolls.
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
    void Function(BuildContext, WidgetBuilder)? by,
    FocusNode? opener,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = window;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _window,
        child: KeyedSubtree(
          key: UniqueKey(),
          child: app(
            Focus(
              focusNode: opener,
              child: const ColoredBox(
                key: _page,
                color: Color(0xFFFFFFFF),
                child: SizedBox.expand(),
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
    (by ?? open)(tester.element(find.byKey(_page)), body ?? note);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  void inMiddle(Rect sheet, Size window) {
    expect(
      sheet.center,
      offsetMoreOrLessEquals(window.center(Offset.zero), epsilon: 5),
      reason: 'It stands at $sheet in a window of $window.',
    );
    expect(sheet.left, greaterThanOrEqualTo(12), reason: '$window');
    expect(sheet.top, greaterThanOrEqualTo(12), reason: '$window');
  }

  void atFoot(Rect sheet, Size window) {
    expect(
      sheet.bottom,
      greaterThan(window.height - 48),
      reason: 'It stands at $sheet in a window of $window.',
    );
    expect(sheet.top, greaterThan(window.height * .3), reason: '$window');
  }

  testWidgets('$name stands in the middle of a wide window, at the foot of a '
      'narrow one', (tester) async {
    for (final window in _wide) {
      await show(tester, window);
      inMiddle(await _drawn(tester), window);
    }
    for (final window in _narrow) {
      await show(tester, window);
      atFoot(await _drawn(tester), window);
    }
    if (openAtFoot != null) {
      const window = Size(1440, 900);
      await show(tester, window, by: openAtFoot);
      atFoot(await _drawn(tester), window);
    }
  });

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
    inMiddle(rest, window);
    await show(tester, window, by: (_, _) {});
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
    inMiddle(await _drawn(tester), window);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text(_note), findsOneWidget);
    inMiddle(await _drawn(tester), window);
  });
}

// Round what is lighter than the page behind the barrier, in the window's top
// corner: the sheet without its shadow.
Future<Rect> _drawn(WidgetTester tester, {bool orNull = false}) async {
  final window = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_window),
  );
  final (pixels, width, height) = (await tester.runAsync(() async {
    final image = await window.toImage();
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final size = (image.width, image.height);
    image.dispose();
    return (bytes, size.$1, size.$2);
  }))!;
  int light(int x, int y) {
    final at = (y * width + x) * 4;
    return pixels.getUint8(at) +
        pixels.getUint8(at + 1) +
        pixels.getUint8(at + 2);
  }

  final page = light(1, 1);
  Rect? sheet;
  for (var y = 0; y < height; y++) {
    int? from, to;
    var many = 0;
    for (var x = 0; x < width; x++) {
      if (light(x, y) - page < 24) continue;
      from ??= x;
      to = x;
      many++;
    }
    // A mark or a glint is no sheet.
    if (many < 40) continue;
    final row = Rect.fromLTRB(from! + 0, y + 0, to! + 1, y + 1);
    sheet = sheet?.expandToInclude(row) ?? row;
  }
  if (sheet == null && !orNull) fail('No sheet is drawn.');
  return sheet ?? Rect.zero;
}

const _window = ValueKey<String>('ui_core_test window');
const _page = ValueKey<String>('ui_core_test page');
const _note = 'Leave the parcel at the side door.';
const _phone = Size(402, 874);
const _narrow = [_phone, Size(599, 900)];
const _wide = [
  Size(600, 800),
  Size(834, 1194),
  Size(1024, 1300),
  Size(1440, 900),
  Size(2560, 1300),
];
