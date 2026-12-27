/// Tests a design system runs on the ranges with a name of its date range
/// picker: "Last 7 days", "This month".
///
/// They stand in a list beside the calendar, and where there is no room for it
/// in a row over it. One press chooses both days, and the one chosen is marked.
///
/// ```dart
/// testNamedDateRanges(
///   app: (child, direction) => PlannerApp(
///     home: child,
///     builder: (context, app) =>
///         Directionality(textDirection: direction, child: app!),
///   ),
///   calendar: (tested) => PlannerRangeCalendar(
///     firstDate: tested.firstDate,
///     lastDate: tested.lastDate,
///     currentDate: tested.currentDate,
///     value: tested.value,
///     onChanged: tested.onChanged,
///     namedRanges: tested.namedRanges,
///   ),
/// );
/// ```
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// What a tested date range picker is given.
typedef NamedDateRangesCase = ({
  DateTime firstDate,
  DateTime lastDate,
  DateTime currentDate,
  RawDateRange? value,
  ValueChanged<RawDateRange> onChanged,
  List<RawNamedDateRange> namedRanges,
});

/// Tests the ranges with a name of a date range picker.
///
/// [app] puts a page into the design system's app, read in a direction.
/// [calendar] makes its calendar that chooses a range, on a page, and [field]
/// the field or the button that opens such a calendar: one of them or both. A
/// press on the field's middle opens it, or one on [opener], and [confirm] is
/// the button that takes the range there, if it has one. [shown] is how the
/// design system writes a name, where it is not as it is given (in capitals).
///
/// In both directions:
///
/// * in a wide window they stand one under the other beside the days, on a phone
///   side by side over them, the one chosen in sight;
/// * a press chooses both days at once, and the one chosen is marked for a screen
///   reader;
/// * Tab reaches them, the arrow keys move between them, Enter chooses;
/// * nothing overflows on a small phone, with large text too;
/// * the same in [field]: in a wide window, on a phone and on its side.
void testNamedDateRanges({
  required Widget Function(Widget child, TextDirection direction) app,
  Widget Function(NamedDateRangesCase tested)? calendar,
  Widget Function(NamedDateRangesCase tested)? field,
  Finder? opener,
  String? confirm,
  String Function(String name)? shown,
}) {
  assert(calendar != null || field != null, 'Nothing to test.');
  final opens = calendar == null;
  String text(String name) => shown?.call(name) ?? name;
  Finder named(String name) => find.text(text(name)).last;
  final phones = const TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  Future<List<RawDateRange>> pump(
    WidgetTester tester,
    Widget Function(NamedDateRangesCase tested) picker,
    Size window, {
    RawDateRange? value,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final told = <RawDateRange>[];
    var chosen = value;
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setState) => KeyedSubtree(
                key: _picker,
                child: picker((
                  firstDate: DateTime(2025),
                  lastDate: _today,
                  currentDate: _today,
                  value: chosen,
                  onChanged: (range) {
                    told.add(range);
                    setState(() => chosen = range);
                  },
                  namedRanges: _named,
                )),
              ),
            ),
          ),
        ),
        direction,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return told;
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(opener ?? find.byKey(_picker));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  // The calendar, on its page or opened from its field.
  Future<List<RawDateRange>> show(
    WidgetTester tester,
    Size window, {
    RawDateRange? value,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    final told = await pump(
      tester,
      calendar ?? field!,
      window,
      value: value,
      textScale: textScale,
      direction: direction,
    );
    if (opens) await open(tester);
    return told;
  }

  // Takes what is chosen where that needs a press of its own.
  Future<void> take(WidgetTester tester) async {
    if (!opens || confirm == null) return;
    await tester.tap(find.text(confirm).last);
    await tester.pumpAndSettle();
  }

  // Where the names stand, and the 15th of the first month.
  ({List<Rect> names, Rect day}) places(WidgetTester tester) => (
    names: [for (final range in _named) tester.getRect(named(range.label))],
    day: tester.getRect(find.text('15').first),
  );

  bool isChosen(WidgetTester tester, String name) {
    final flags = tester
        .getSemantics(named(name))
        .getSemanticsData()
        .flagsCollection;
    return flags.isSelected == Tristate.isTrue ||
        flags.isChecked == CheckedState.isTrue ||
        flags.isToggled == Tristate.isTrue;
  }

  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    final reads = rtl ? 'right to left' : 'left to right';

    testWidgets('named ranges stand beside the days, $reads', (tester) async {
      final semantics = tester.ensureSemantics();
      final told = await show(
        tester,
        const Size(1200, 900),
        value: _lastWeek,
        direction: direction,
      );
      final (:names, :day) = places(tester);
      for (final (i, name) in names.indexed) {
        if (i > 0) expect(name.top, greaterThanOrEqualTo(names[i - 1].bottom));
        expect(
          rtl ? name.left - day.right : day.left - name.right,
          greaterThan(-1),
        );
      }
      expect(isChosen(tester, 'Last 7 days'), isTrue);
      expect(isChosen(tester, 'Last month'), isFalse);
      await tester.tap(named('Last month'));
      await tester.pumpAndSettle();
      if (!opens || confirm != null) {
        expect(isChosen(tester, 'Last 7 days'), isFalse);
        expect(isChosen(tester, 'Last month'), isTrue);
      }
      await take(tester);
      expect(told, [_october]);
      semantics.dispose();
    });

    testWidgets(
      'named ranges stand in a row over the days on a phone, $reads',
      (tester) async {
        final told = await show(
          tester,
          const Size(360, 740),
          value: _october,
          direction: direction,
        );
        final (:names, :day) = places(tester);
        for (final name in names) {
          expect(name.center.dy, moreOrLessEquals(names[0].center.dy));
          expect(name.bottom, lessThan(day.top));
        }
        expect(named('Last month').hitTestable(), findsOne);
        await tester.drag(named('Last month'), Offset(rtl ? -900 : 900, 0));
        await tester.pumpAndSettle();
        expect(told, isEmpty);
        await tester.tap(named('Yesterday'));
        await tester.pumpAndSettle();
        await take(tester);
        expect(told, [_yesterday]);
      },
      variant: phones,
    );
  }

  testWidgets('named ranges answer the keyboard', (tester) async {
    final told = await show(tester, const Size(1200, 900), value: _lastWeek);
    Rect focused() => FocusManager.instance.primaryFocus!.rect;
    for (var tabs = 0; tabs < 9; tabs++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (focused().contains(tester.getCenter(named('Last 7 days'))) &&
          focused().height < 80) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused().contains(tester.getCenter(named('Last 30 days'))), isTrue);
    expect(told, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await take(tester);
    expect(told, [RawDateRange(DateTime(2026, 10, 20), _today)]);
  });

  testWidgets('named ranges fit a small phone', (tester) async {
    for (final textScale in const [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        await show(
          tester,
          const Size(320, 568),
          value: _lastWeek,
          textScale: textScale,
          direction: direction,
        );
        expect(
          tester.getSize(find.byKey(_picker)).width,
          lessThanOrEqualTo(288),
        );
      }
    }
  }, variant: phones);

  if (field == null) return;
  for (final (window, platform) in const [
    (Size(1200, 900), TargetPlatform.macOS),
    (Size(360, 740), TargetPlatform.android),
    (Size(320, 568), TargetPlatform.iOS),
    (Size(740, 360), TargetPlatform.android),
  ]) {
    testWidgets('named ranges in what a field opens, '
        '${window.width.toInt()} x ${window.height.toInt()}', (tester) async {
      final told = await pump(tester, field, window, value: _lastWeek);
      await open(tester);
      await tester.ensureVisible(named('Last month'));
      await tester.pumpAndSettle();
      await tester.tap(named('Last month'));
      await tester.pumpAndSettle();
      // A sheet may have such a button where a panel has none.
      if (confirm != null && find.text(confirm).evaluate().isNotEmpty) {
        expect(told, isEmpty);
        await tester.tap(find.text(confirm).last);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      expect(told, [_october]);
    }, variant: TargetPlatformVariant.only(platform));
  }
}

const _picker = ValueKey('the tested date range picker');

// A Wednesday.
final _today = DateTime(2026, 11, 18);
final _lastWeek = RawDateRange(DateTime(2026, 11, 12), _today);
final _october = RawDateRange(DateTime(2026, 10), DateTime(2026, 10, 31));
final _yesterday = RawDateRange(DateTime(2026, 11, 17), DateTime(2026, 11, 17));

final _named = [
  const RawNamedDateRange.today('Today'),
  const RawNamedDateRange.yesterday('Yesterday'),
  RawNamedDateRange.lastDays(7, 'Last 7 days'),
  RawNamedDateRange.lastDays(30, 'Last 30 days'),
  const RawNamedDateRange.thisMonth('This month'),
  const RawNamedDateRange.lastMonth('Last month'),
];
