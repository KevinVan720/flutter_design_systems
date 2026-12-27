// Ranges with a name in FrostedDateRangePicker and FrostedDateRangeField: a column beside two months, a row of chips over
// one; a press chooses both ends.
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

final _today = DateTime(2026, 11, 18);
final _firstDate = DateTime(2025);

final _named = [
  const RawNamedDateRange.today('Today'),
  const RawNamedDateRange.yesterday('Yesterday'),
  RawNamedDateRange.lastDays(7, 'Last 7 days'),
  RawNamedDateRange.lastDays(30, 'Last 30 days'),
  const RawNamedDateRange.thisMonth('This month'),
  const RawNamedDateRange.lastMonth('Last month'),
  const RawNamedDateRange.thisQuarter('This quarter'),
];

final _week = RawDateRange(DateTime(2026, 11, 12), _today);
final _october = RawDateRange(DateTime(2026, 10), DateTime(2026, 10, 31));

Future<List<RawDateRange>> _pump(
  WidgetTester tester,
  Size window, {
  bool field = false,
  RawDateRange? value,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final told = <RawDateRange>[];
  var span = value;
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, setState) {
              void take(RawDateRange range) => setState(() {
                told.add(range);
                span = range;
              });
              return field
                  ? FrostedDateRangeField(
                      labelText: 'Period',
                      value: span,
                      firstDate: _firstDate,
                      lastDate: _today,
                      currentDate: _today,
                      namedRanges: _named,
                      onChanged: take,
                    )
                  : FrostedDateRangePicker(
                      value: span,
                      firstDate: _firstDate,
                      lastDate: _today,
                      currentDate: _today,
                      namedRanges: _named,
                      onChanged: take,
                    );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return told;
}

bool _chosen(String name) =>
    find.semantics
        .byLabel(name)
        .evaluate()
        .single
        .getSemanticsData()
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;

    testWidgets('beside two months, one under the other: ${direction.name}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final told = await _pump(
        tester,
        const Size(1200, 800),
        value: _week,
        direction: direction,
      );
      final names = [
        for (final range in _named) tester.getRect(find.text(range.label)),
      ];
      final month = tester.getRect(find.text('November 2026'));
      for (final (i, at) in names.indexed) {
        expect(rtl ? at.right : at.left, rtl ? names[0].right : names[0].left);
        if (i > 0) expect(at.top, greaterThanOrEqualTo(names[i - 1].bottom));
        expect(rtl ? at.left > month.right : at.right < month.left, isTrue);
      }
      expect(
        names.first.center.dy,
        moreOrLessEquals(month.center.dy, epsilon: 1),
      );
      // The months at their widest stand in the middle of the room beside them.
      final october = tester.getRect(find.text('October 2026'));
      expect(
        (october.center.dx + month.center.dx) / 2,
        moreOrLessEquals(rtl ? 16 + 976 / 2 : 1184 - 976 / 2, epsilon: 1),
      );
      expect(_chosen('Last 7 days'), isTrue);
      expect(_chosen('Last month'), isFalse);
      await tester.tap(find.text('Last month'));
      await tester.pumpAndSettle();
      // Once, whole: never its start alone.
      expect(told, [_october]);
      expect(_chosen('Last 7 days'), isFalse);
      expect(_chosen('Last month'), isTrue);
      expect(find.text('October 2026'), findsOne);
      expect(find.text('November 2026'), findsOne);
      handle.dispose();
    });

    testWidgets('on a phone in a row over the month that scrolls: '
        '${direction.name}', (tester) async {
      final told = await _pump(
        tester,
        const Size(390, 844),
        value: _october,
        direction: direction,
      );
      expect(tester.takeException(), isNull);
      final month = tester.getRect(find.text('October 2026'));
      for (final range in _named) {
        expect(
          tester.getRect(find.text(range.label)).bottom,
          lessThan(month.top),
        );
      }
      // The chosen one stands in sight, though it is the sixth.
      expect(find.text('Last month').hitTestable(), findsOne);
      expect(find.text('Today').hitTestable(), findsNothing);
      await tester.drag(find.text('Last month'), Offset(rtl ? -900 : 900, 0));
      await tester.pumpAndSettle();
      expect(told, isEmpty);
      final today = tester.getRect(find.text('Today'));
      expect(rtl ? 390 - today.right : today.left, inInclusiveRange(16, 32));
      await tester.tap(find.text('Last 7 days'));
      await tester.pumpAndSettle();
      expect(told, [_week]);
      expect(find.text('November 2026'), findsOne);
    });
  }

  testWidgets('from the keyboard: one tab stop, arrows, Enter', (tester) async {
    final told = await _pump(tester, const Size(1200, 800), value: _week);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(told, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(told, [RawDateRange(_today, _today)]);
  });

  testWidgets('a field: the card has them beside the month where there is '
      'room, all in sight', (tester) async {
    final told = await _pump(
      tester,
      const Size(1200, 800),
      field: true,
      value: _week,
    );
    await tester.tap(find.byType(FrostedDateRangeField));
    await tester.pumpAndSettle();
    final month = tester.getRect(find.text('November 2026'));
    for (final range in _named) {
      final name = find.text(range.label);
      expect(name.hitTestable(), findsOne);
      expect(tester.getRect(name).right, lessThan(month.left));
    }
    // Then a narrower window has them in a row over it.
    tester.view.physicalSize = const Size(560, 800);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Last 7 days')).bottom,
      lessThan(tester.getRect(find.text('November 2026')).top),
    );
    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final yesterday = DateTime(2026, 11, 17);
    expect(told, [RawDateRange(yesterday, yesterday)]);
  });

  for (final platform in const [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final (window, scale) in const [
      (Size(320, 568), 1.0),
      (Size(360, 740), 1.0),
      (Size(390, 844), 1.0),
      (Size(390, 844), 2.0),
      (Size(740, 360), 1.0),
      (Size(740, 360), 1.3),
      (Size(844, 390), 1.0),
      (Size(1200, 800), 1.0),
    ]) {
      testWidgets('a field: a press, then OK, ${window.width.toInt()} x '
          '${window.height.toInt()} at $scale', (tester) async {
        final told = await _pump(tester, window, field: true, scale: scale);
        await tester.tap(find.byType(FrostedDateRangeField));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Last month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Last month'));
        await tester.pumpAndSettle();
        expect(told, isEmpty);
        expect(find.text('OK').hitTestable(), findsOne);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(told, [_october]);
        expect(tester.takeException(), isNull);
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('in the card the whole month and both acts are in sight', (
      tester,
    ) async {
      await _pump(tester, const Size(390, 844), field: true, value: _week);
      await tester.tap(find.byType(FrostedDateRangeField));
      await tester.pumpAndSettle();
      expect(find.text('Last 7 days').hitTestable(), findsOne);
      for (var day = 1; day <= 30; day++) {
        expect(find.text('$day').hitTestable(), findsOne, reason: '$day');
      }
      expect(find.text('Cancel').hitTestable(), findsOne);
      expect(find.text('OK').hitTestable(), findsOne);
    }, variant: TargetPlatformVariant.only(platform));
  }
}
