// The date dialogs whole on phones 320 to 390 wide, at 100% and 130% text, in both directions: the seven days share the
// width, as Material's calendar's do, and the range dialog's sides give way before its days do. At 320 the date sheet
// hid Saturday and cut Friday and the range dialog hid both; at 360 the range dialog hid Saturday, and up to 395 it cut
// the forward arrow.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

const _root = Key('root');

Future<BuildContext> _phone(
  WidgetTester tester,
  double width, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Widget? child,
}) async {
  tester.view
    ..physicalSize = Size(width, 700)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext page;
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: neumorphicApp(
        Builder(
          builder: (context) {
            page = context;
            return child ?? const SizedBox.expand();
          },
        ),
        width: width,
        textScale: scale,
        direction: direction,
      ),
    ),
  );
  return page;
}

/// Dismisses the dialog on [page], which puts its controller away.
Future<void> _close(WidgetTester tester, BuildContext page) async {
  Navigator.of(page).pop();
  await tester.pumpAndSettle();
}

/// The thirty days of November 2026 in [calendar] stand whole inside it, each number in its own seventh, nothing there
/// scrolls sideways, and the month keeps [clear] to the sides of the slab it stands on.
void _whole(
  WidgetTester tester,
  Type calendar, {
  required Type on,
  required double clear,
}) {
  expect(tester.takeException(), isNull);
  final month = find.byType(calendar);
  for (final s in tester.stateList<ScrollableState>(
    find.descendant(of: month, matching: find.byType(Scrollable)),
  )) {
    if (s.position.axis == Axis.horizontal) {
      expect(s.position.maxScrollExtent, 0, reason: 'the month scrolls');
    }
  }
  final slab = tester.getRect(
    find
        .descendant(
          of: find.byType(on),
          matching: find.byType(NeumorphicSurface),
        )
        .first,
  );
  final box = tester.getRect(month);
  expect(box.left - slab.left, greaterThanOrEqualTo(clear));
  expect(slab.right - box.right, greaterThanOrEqualTo(clear));
  for (final arrow in find.byType(NeumorphicIconButton).evaluate()) {
    final at = tester.getRect(find.byWidget(arrow.widget));
    expect(
      box.left - .01 <= at.left && at.right <= box.right + .01,
      isTrue,
      reason: 'an arrow at $at outside $box',
    );
  }
  for (var day = 1; day <= 30; day++) {
    final at = tester.getRect(
      find.descendant(of: month, matching: find.text('$day')).first,
    );
    // November 2026 starts on a Sunday, the week's first column.
    final rtl = Directionality.of(tester.element(month)) == TextDirection.rtl;
    final column = rtl ? 6 - (day - 1) % 7 : (day - 1) % 7;
    final left = box.left + column * box.width / 7;
    expect(
      left + 3 <= at.left && at.right <= left + box.width / 7 - 3,
      isTrue,
      reason: 'day $day at $at outside its column from $left',
    );
  }
}

final _first = DateTime(2026), _last = DateTime(2027, 12, 31);
final _span = RawDateRange(DateTime(2026, 11, 12), DateTime(2026, 11, 18));

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadNeumorphicGlyphs();
  });

  for (final width in const [320.0, 360.0, 375.0, 389.0, 390.0]) {
    for (final scale in const [1.0, 1.3]) {
      for (final direction in TextDirection.values) {
        final at = '$width wide, ${scale}x, ${direction.name}';

        testWidgets('the date sheet shows its seven days: $at', (tester) async {
          final page = await _phone(
            tester,
            width,
            scale: scale,
            direction: direction,
          );
          final picked = showNeumorphicDatePicker(
            page,
            value: DateTime(2026, 11, 20),
          );
          await tester.pumpAndSettle();
          _whole(
            tester,
            NeumorphicDatePicker,
            on: NeumorphicBottomSheet,
            clear: 20,
          );
          // A Saturday, the last column.
          await tester.tap(find.text('28'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Choose'));
          await tester.pumpAndSettle();
          expect(await picked, DateTime(2026, 11, 28));
        });

        testWidgets('the range dialog shows its seven days: $at', (
          tester,
        ) async {
          final page = await _phone(
            tester,
            width,
            scale: scale,
            direction: direction,
          );
          final picked = showNeumorphicDateRangePicker(
            page,
            firstDate: _first,
            lastDate: _last,
            initialDateRange: _span,
          );
          await tester.pumpAndSettle();
          _whole(tester, NeumorphicCalendar, on: NeumorphicDialog, clear: 12);
          await tester.tap(find.text('22'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('28'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Done'));
          await tester.tap(find.text('Done'));
          await tester.pumpAndSettle();
          expect(
            await picked,
            RawDateRange(DateTime(2026, 11, 22), DateTime(2026, 11, 28)),
          );
        });

        testWidgets('the date and time sheet shows its seven days: $at', (
          tester,
        ) async {
          await _phone(
            tester,
            width,
            scale: scale,
            direction: direction,
            child: NeumorphicDateTimePicker(
              labelText: 'Call at',
              value: DateTime(2026, 11, 20, 9, 30),
              firstDate: _first,
              lastDate: _last,
              onChanged: (_) {},
            ),
          );
          await tester.tap(find.byType(NeumorphicIconButton));
          await tester.pumpAndSettle();
          final sheet = find.byType(NeumorphicBottomSheet);
          final slab = tester.getRect(sheet);
          for (var day = 1; day <= 30; day++) {
            final number = tester.getRect(
              find.descendant(of: sheet, matching: find.text('$day')).first,
            );
            expect(
              slab.left + 20 <= number.left && number.right <= slab.right - 20,
              isTrue,
              reason: 'day $day at $number outside $slab',
            );
          }
        });
      }
    }
  }

  testWidgets("a theme's own dialog padding stays on a narrow phone", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      NeumorphicApp(
        builder: (context, child) => NeumorphicTheme(
          data: NeumorphicTheme.of(context).copyWith(
            dialogStyle: const NeumorphicStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(22)),
            ),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(
      showNeumorphicDateRangePicker(page, firstDate: _first, lastDate: _last),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(NeumorphicCalendar)).left, 20 + 22);
    await _close(tester, page);
  });

  for (final width in const [320.0, 390.0, 412.0]) {
    testWidgets("a range's channel has no seam between its days, $width wide", (
      tester,
    ) async {
      final page = await _phone(tester, width);
      unawaited(
        showNeumorphicDateRangePicker(
          page,
          firstDate: _first,
          lastDate: _last,
          initialDateRange: _span,
        ),
      );
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(_root),
      );
      final image = (await tester.runAsync(boundary.toImage))!;
      final bytes = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      final from = tester.getCenter(find.text('16'));
      final to = tester.getCenter(find.text('17'));
      // Over the figures, where the channel is straight.
      final y = from.dy.round() - 13;
      final tones = {
        for (var x = from.dx.round(); x <= to.dx.round(); x++)
          bytes.getUint32((y * image.width + x) * 4),
      };
      image.dispose();
      expect(tones, hasLength(1));
      await _close(tester, page);
    });
  }

  testWidgets('the range dialog says what to choose once', (tester) async {
    final page = await _phone(tester, 390);
    unawaited(
      showNeumorphicDateRangePicker(page, firstDate: _first, lastDate: _last),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose dates'), findsOneWidget);
    expect(find.text('Choose a date'), findsNothing);
    expect(find.text('Start – End'), findsOneWidget);
    await _close(tester, page);
  });
}
