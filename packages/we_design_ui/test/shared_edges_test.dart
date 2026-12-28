// What stands over each other begins and ends on the same lines.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawNavigationMode;
import 'package:we_design_ui/we_design_ui.dart';

const _side = 16.0;
final _first = DateTime(2020), _last = DateTime(2032);

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Size window = const Size(390, 844),
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WeApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) =>
          Directionality(textDirection: direction, child: page!),
      home: SingleChildScrollView(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _form({DateTime? born, List<String> tags = const ['Research']}) =>
    WeListGroup(
      children: [
        WeSelect<String>(
          labelText: 'Paper',
          items: const [WeSelectItem(value: 'a', label: 'A4')],
          value: 'a',
          onChanged: (_) {},
        ),
        WeDatePicker(
          labelText: 'Due',
          value: DateTime(2026, 6, 18),
          firstDate: _first,
          lastDate: _last,
          onChanged: (_) {},
        ),
        WeDateField(labelText: 'Born', value: born, onChanged: (_) {}),
        WeNumberField(
          labelText: 'Copies',
          value: 3,
          suffixText: 'sheets',
          onChanged: (_) {},
        ),
        WeTagInput<String>(
          labelText: 'Labels',
          values: tags,
          onChanged: (_) {},
        ),
      ],
    );

void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  for (final (born, first) in [
    (DateTime(2026, 6, 18), '6'),
    (DateTime(2026, 11, 18), '11'),
    (null, 'mm'),
  ]) {
    testWidgets('the values of a form begin on one line: a day that begins '
        'with "$first"', (tester) async {
      await _show(tester, _form(born: born));
      final line = tester.getRect(find.text('A4')).left;
      expect(line, _side + 105);
      expect(
        tester.getRect(find.text(first)).left,
        moreOrLessEquals(line, epsilon: 0.5),
      );
      expect(tester.getRect(find.text('Jun 18, 2026')).left, line);
    }, variant: platforms);
  }

  testWidgets('the signs at the end of a form end on one line', (tester) async {
    await _show(tester, _form(born: DateTime(2026, 6, 18)));
    final signs = find.byWidgetPredicate(
      (widget) => widget is WeIcon && widget.icon == WeIcons.calendar,
    );
    expect(signs, findsNWidgets(2));
    for (final sign in signs.evaluate()) {
      expect(tester.getRect(find.byWidget(sign.widget)).right, 390 - _side);
    }
  }, variant: platforms);

  testWidgets('a figure and its unit stand together', (tester) async {
    await _show(tester, _form());
    final figure = tester.getRect(find.byType(EditableText).at(0));
    final unit = tester.getRect(find.text('sheets'));
    expect(unit.left - figure.right, inInclusiveRange(0, 12));
    expect(figure.width, lessThan(40));
  }, variant: platforms);

  testWidgets('without tags the hint has the whole line', (tester) async {
    await _show(
      tester,
      WeTagInput<String>(
        labelText: 'Labels',
        hintText: 'Research, field work, print',
        values: const [],
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSize(find.byType(EditableText)).width,
      greaterThan(390 - 2 * _side - 105 - 40),
    );
  }, variant: platforms);

  testWidgets('the grips of a list end on the line of its other signs', (
    tester,
  ) async {
    await _show(
      tester,
      WeReorderableList<String>(
        items: const ['One', 'Two'],
        labelOf: (item) => item,
        onReorder: (_, _) {},
      ),
    );
    final grip = tester.getRect(
      find
          .byWidgetPredicate(
            (widget) => widget is WeIcon && widget.icon == WeIcons.dragHandle,
          )
          .first,
    );
    // The icon is drawn five of twenty-four in.
    expect(
      grip.right - grip.width * 5 / 24,
      moreOrLessEquals(390 - _side, epsilon: 0.5),
    );
  }, variant: platforms);

  testWidgets('tags take no line for writing until it is written in', (
    tester,
  ) async {
    await _show(
      tester,
      _form(tags: const ['Research', 'Field work in the old town']),
    );
    double under() =>
        tester.getRect(find.byType(WeTagInput<String>)).bottom -
        tester.getRect(find.text('Field work in the old town')).bottom;
    expect(under(), lessThan(24));
    await tester.tap(find.byType(WeTagInput<String>));
    await tester.pumpAndSettle();
    expect(under(), greaterThan(48));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final direction in TextDirection.values) {
    testWidgets('named ranges begin on the line of the rows under them, '
        '${direction.name}', (tester) async {
      await _show(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WeCard(
              child: WeCalendar.range(
                firstDate: _first,
                lastDate: _last,
                onRangeChanged: (_) {},
                namedRanges: const [
                  RawNamedDateRange.today('Today'),
                  RawNamedDateRange.thisMonth('This month'),
                ],
              ),
            ),
            const WeListGroup(children: [WeListTile(title: Text('Receipts'))]),
          ],
        ),
        window: const Size(1200, 900),
        direction: direction,
      );
      double start(String words) {
        final rect = tester.getRect(find.text(words));
        return direction == TextDirection.ltr ? rect.left : 1200 - rect.right;
      }

      expect(start('Today'), start('Receipts'));
      expect(start('This month'), start('Receipts'));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('nothing of a row that goes on shows past its edge', (
    tester,
  ) async {
    await _show(
      tester,
      WeCard(
        child: WeCalendar.range(
          firstDate: _first,
          lastDate: _last,
          onRangeChanged: (_) {},
          namedRanges: [
            const RawNamedDateRange.today('Today'),
            RawNamedDateRange.lastDays(7, 'Last 7 days'),
            RawNamedDateRange.lastDays(14, 'Last 14 days'),
            const RawNamedDateRange.thisMonth('This month'),
            const RawNamedDateRange.lastMonth('Last month'),
          ],
        ),
      ),
    );
    expect(tester.getRect(find.text('This month')).right, greaterThan(374));
    final y = tester.getCenter(find.text('Today')).dy.floor();
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final bytes = (await tester.runAsync(() async {
      final image = await layer.toImage(const Rect.fromLTWH(0, 0, 390, 844));
      final data = await image.toByteData();
      image.dispose();
      return data!;
    }))!;
    Color at(int x) => Color.fromARGB(
      255,
      bytes.getUint8((y * 390 + x) * 4),
      bytes.getUint8((y * 390 + x) * 4 + 1),
      bytes.getUint8((y * 390 + x) * 4 + 2),
    );
    expect(at(20), isNot(at(385)));
    for (var x = 374; x < 390; x++) {
      expect(at(x), const Color(0xFFFFFFFF), reason: 'at $x');
    }
  });

  testWidgets('a toast stands in the middle of the page beside a side bar, as '
      'wide as its words', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      WeApp(
        home: WeScaffold(
          modeForWidth: (_) => RawNavigationMode.sidebar,
          destinations: const [
            WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
            WeDestination(icon: WeIcon(WeIcons.done), label: 'Tasks'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: Builder(
            builder: (context) {
              page = context;
              return const Center(child: Text('The page'));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final middle = tester.getCenter(find.text('The page')).dx;
    expect(middle, greaterThan(720));
    for (final action in [null, const Text('Undo')]) {
      showWeToast(
        page,
        const Text('Moved'),
        actionLabel: action,
        onAction: action == null ? null : () {},
      );
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('Moved'));
      if (action == null) {
        expect(words.center.dx, moreOrLessEquals(middle, epsilon: 0.5));
      } else {
        final undo = tester.getRect(find.text('Undo'));
        expect(undo.right - words.left, lessThan(160));
        expect(
          (undo.right + words.left) / 2,
          moreOrLessEquals(middle, epsilon: 16),
        );
      }
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a day chosen on a narrow phone keeps its corners', (
    tester,
  ) async {
    await _show(
      tester,
      Padding(
        padding: const EdgeInsets.all(_side),
        child: WeCalendar.range(
          firstDate: _first,
          lastDate: _last,
          currentDate: DateTime(2026, 6, 18),
          selectedRange: WeDateRange(
            start: DateTime(2026, 6, 12),
            end: DateTime(2026, 6, 18),
          ),
          onRangeChanged: (_) {},
        ),
      ),
      window: const Size(320, 640),
    );
    Rect block(String day) => tester.getRect(
      find.ancestor(of: find.text(day), matching: find.byType(WeSurface)).first,
    );
    expect(block('12').right, lessThanOrEqualTo(block('13').left + 0.01));
    expect(block('14').left, greaterThanOrEqualTo(_side - 0.01));
  });

  testWidgets('a name on two lines keeps its room in the cell', (tester) async {
    await _show(
      tester,
      WeListGroup(
        children: [
          for (final name in ['Time', 'Reminder time today']) ...[
            WeTextField(labelText: name),
            WeTimeField(
              labelText: '$name,',
              value: const WeTimeOfDay(hour: 9, minute: 30),
              onChanged: (_) {},
            ),
          ],
        ],
      ),
    );
    for (final (kind, name) in [
      (WeTextField, 'Reminder time today'),
      (WeTimeField, 'Reminder time today,'),
    ]) {
      final cell = tester.getRect(
        find.ancestor(of: find.text(name), matching: find.byType(kind)),
      );
      final words = tester.getRect(find.text(name));
      expect(words.height, greaterThan(40), reason: name);
      expect(words.top - cell.top, moreOrLessEquals(_side, epsilon: 1));
      expect(cell.bottom - words.bottom, moreOrLessEquals(_side, epsilon: 1));
    }
    final short = find.ancestor(
      of: find.text('Time'),
      matching: find.byType(WeTextField),
    );
    expect(tester.getSize(short).height, moreOrLessEquals(56, epsilon: 1));
  });

  testWidgets('the words of commands begin on one line', (tester) async {
    await _show(
      tester,
      SizedBox(
        height: 500,
        child: WeCommandPalette(
          commands: [
            for (final (label, wide) in [('One', 18.0), ('Two', 24.0)])
              WeCommand(
                label: label,
                icon: SizedBox.square(dimension: wide),
                onPressed: () {},
              ),
            WeCommand(label: 'Three', onPressed: () {}),
          ],
        ),
      ),
    );
    final starts = {
      for (final label in ['One', 'Two', 'Three'])
        tester.getTopLeft(find.text(label)).dx,
    };
    expect(starts, hasLength(1));
  });

  testWidgets('a name with a word too long for the column stands over', (
    tester,
  ) async {
    await _show(
      tester,
      const WeListGroup(
        children: [
          WeTextField(labelText: 'Attachments', hintText: 'a'),
          WeTextField(labelText: 'Verantwortlichkeit', hintText: 'b'),
        ],
      ),
    );
    Rect of(String words) => tester.getRect(find.text(words));
    expect(of('a').left, greaterThan(of('Attachments').left));
    expect(of('b').left, moreOrLessEquals(of('Verantwortlichkeit').left));
    expect(of('b').top, greaterThanOrEqualTo(of('Verantwortlichkeit').bottom));
    expect(of('Verantwortlichkeit').height, lessThan(30));
  });

  for (final expanded in [false, true]) {
    testWidgets('segments keep their places, ${expanded ? 'whole' : 'small'}', (
      tester,
    ) async {
      var value = 0;
      await _show(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topLeft,
            child: WeSegmentedButton<int>(
              expanded: expanded,
              segments: const [
                WeSegment(value: 0, label: 'Projects'),
                WeSegment(value: 1, label: 'Team'),
                WeSegment(value: 2, label: 'Timesheets'),
              ],
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      List<Offset> centres() => [
        for (final label in ['Projects', 'Team', 'Timesheets'])
          tester.getCenter(find.text(label)),
        tester.getBottomRight(find.byType(WeSegmentedButton<int>)),
      ];
      final before = centres();
      await tester.tap(find.text('Timesheets'));
      await tester.pumpAndSettle();
      final after = centres();
      for (final (i, place) in before.indexed) {
        expect(after[i].dx, moreOrLessEquals(place.dx, epsilon: 0.01));
      }
    });
  }
}
