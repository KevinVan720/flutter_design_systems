// What a pointer, a press and the keyboard do to a part is seen on every ground it
// stands on, once, and in its own box.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

final _mac = TargetPlatformVariant.only(TargetPlatform.macOS);

double _light(Color color) => color.computeLuminance();

// The piece nearest round [inner].
NothingFace _face(WidgetTester tester, Finder inner) => tester
    .widget<NothingSurface>(
      find.ancestor(of: inner, matching: find.byType(NothingSurface)).first,
    )
    .face;

// On the page: what is shown alone has none behind it.
Widget _page(NothingThemeData theme, Widget child) => ColoredBox(
  color: theme.colors.page,
  child: Padding(padding: const EdgeInsets.all(20), child: child),
);

Future<void> _tab(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(nothingLoadFonts);

  for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
    final c = theme.colors;
    final name = c.brightness.name;

    testWidgets('a row under the pointer is neither the card nor the page, '
        '$name', (tester) async {
      await show(
        tester,
        theme: theme,
        NothingListGroup(
          children: [
            NothingListTile(title: const Text('Hang the signs'), onTap: () {}),
            NothingListTile(title: const Text('Print the map'), onTap: () {}),
          ],
        ),
      );
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      final row = tester.getRect(find.text('Hang the signs'));
      final beside = Offset(row.right + 20, row.center.dy);
      final Color rest = await pixel(tester, beside);
      await pointer.moveTo(row.center);
      await tester.pumpAndSettle();
      final Color over = await pixel(tester, beside);
      expect((over.r - rest.r).abs(), greaterThan(0.04));
      expect((over.r - c.page.r).abs(), greaterThan(0.02));
    }, variant: _mac);

    testWidgets('the ring on a chosen row is seen on it, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        NothingListGroup(
          children: [
            NothingListTile(
              selected: true,
              title: const Text('Hang the signs'),
              onTap: () {},
            ),
          ],
        ),
      );
      await _tab(tester);
      final row = tester.getRect(find.byType(NothingListTile));
      final ring = await pixel(tester, Offset(row.left + 3, row.center.dy));
      expect((_light(ring) - _light(c.main)).abs(), greaterThan(0.5));
    }, variant: _mac);
  }

  testWidgets('the ring stays off what stands beside its piece', (
    tester,
  ) async {
    final theme = NothingThemeData.light();
    final c = theme.colors;
    for (final (part, piece) in <(Widget, Finder)>[
      (
        NothingToolbar(
          children: [
            NothingIconButton.plain(
              icon: const Text('B'),
              semanticLabel: 'Bold',
              onPressed: () {},
            ),
            NothingIconButton.plain(
              icon: const Text('I'),
              semanticLabel: 'Italic',
              onPressed: () {},
            ),
          ],
        ),
        find.text('B'),
      ),
      (
        NothingButtonGroup(
          items: [
            NothingButtonGroupItem(label: 'Day', onPressed: () {}),
            NothingButtonGroupItem(label: 'Week', onPressed: () {}),
          ],
        ),
        find.text('Day'),
      ),
    ]) {
      await show(tester, theme: theme, part);
      await _tab(tester);
      final box = tester.getRect(
        find.ancestor(of: piece, matching: find.byType(NothingSurface)).first,
      );
      expect(_face(tester, piece).focus, 1);
      final own = await pixel(tester, Offset(box.right - 3, box.center.dy));
      final next = await pixel(tester, Offset(box.right + 3, box.center.dy));
      expect(_light(own), closeTo(_light(c.ink), 0.05));
      expect(_light(next), greaterThan(0.5));
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: _mac);

  testWidgets('the ring round the first card of a column is whole', (
    tester,
  ) async {
    final theme = NothingThemeData.light();
    await show(
      tester,
      theme: theme,
      width: 600,
      SizedBox(
        height: 300,
        child: NothingBoard<String>(
          columns: const [
            RawBoardColumn(id: 'todo', label: 'To do', items: ['Book a room']),
          ],
          labelOf: (item) => item,
          onMove: (_) {},
          itemBuilder: (context, item) => Text(item),
        ),
      ),
    );
    await _tab(tester);
    final card = tester.getRect(
      find
          .ancestor(
            of: find.text('Book a room'),
            matching: find.byType(NothingSurface),
          )
          .first,
    );
    for (final place in [
      card.topCenter + const Offset(0, 3),
      card.bottomCenter - const Offset(0, 3),
      card.centerLeft + const Offset(3, 0),
      card.centerRight - const Offset(3, 0),
    ]) {
      expect(
        _light(await pixel(tester, place)),
        closeTo(_light(theme.colors.ink), 0.05),
        reason: '$place of $card',
      );
    }
  }, variant: _mac);

  testWidgets('the ring round a pie chart is clear of it', (tester) async {
    final theme = NothingThemeData.light();
    await show(
      tester,
      theme: theme,
      _page(
        theme,
        const NothingDonutChart(
          semanticLabel: 'Budget',
          legend: false,
          slices: [
            NothingPieSlice(label: 'Print', value: 3),
            NothingPieSlice(label: 'Travel', value: 1),
          ],
        ),
      ),
    );
    await _tab(tester);
    final chart = tester.getRect(
      find
          .descendant(
            of: find.byType(NothingDonutChart),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    // From outside in: the ring, the page, the first slice.
    final met = <bool>[];
    for (var x = chart.right + 8; x > chart.right - 6; x--) {
      final dark =
          _light(await pixel(tester, Offset(x, chart.center.dy))) < 0.3;
      if (met.isEmpty || met.last != dark) met.add(dark);
    }
    expect(met, [false, true, false, true]);
  }, variant: _mac);

  testWidgets('the keyboard has a ring round the handle it moves', (
    tester,
  ) async {
    for (final slider in [
      NothingSlider(value: 0.4, onChanged: (_) {}),
      NothingRangeSlider(
        values: const NothingRangeValues(0.2, 0.7),
        onChanged: (_) {},
      ),
    ]) {
      await show(tester, slider);
      await _tab(tester);
      final ringed = find.byWidgetPredicate(
        (w) => w is NothingSurface && w.face.focus == 1,
      );
      expect(ringed, findsOneWidget);
      expect(tester.getSize(ringed).width, lessThan(16));
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: _mac);

  testWidgets("a colour picker's knob in use is seen on any colour", (
    tester,
  ) async {
    await show(
      tester,
      NothingColorPicker(value: const Color(0xFF3F8F8A), onChanged: (_) {}),
    );
    await _tab(tester);
    final rings = [
      for (final piece in tester.widgetList<NothingSurface>(
        find.byType(NothingSurface),
      ))
        if (piece.face.shadows case final rings? when rings.isNotEmpty) rings,
    ];
    expect(rings, hasLength(1));
    expect(
      (_light(rings.single.first.color) - _light(rings.single.last.color))
          .abs(),
      greaterThan(0.8),
    );
  }, variant: _mac);

  testWidgets('a star that the keyboard is at has its ring and no ground', (
    tester,
  ) async {
    await show(tester, NothingRating(value: 3, onChanged: (_) {}));
    await _tab(tester);
    final faces = tester
        .widgetList<NothingSurface>(
          find.descendant(
            of: find.byType(NothingRating),
            matching: find.byType(NothingSurface),
          ),
        )
        .map((piece) => piece.face);
    expect(faces.where((face) => face.focus == 1), hasLength(1));
    expect(faces.where((face) => face.fill.a * face.opacity > 0.01), isEmpty);
  }, variant: _mac);

  testWidgets('a field without a line and a ground has no frame in any state', (
    tester,
  ) async {
    await show(
      tester,
      const NothingTextField(
        hintText: 'Write a comment',
        style: NothingStyle(
          side: WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
        ),
      ),
    );
    await tester.tap(find.byType(NothingTextField));
    await tester.pumpAndSettle();
    final face = _face(tester, find.byType(EditableText));
    expect((face.fill.a, face.focus), (0, 0));
    expect(face.rim!.style, BorderStyle.none);
  });

  testWidgets('a button in a field has its ring, and the field no black line', (
    tester,
  ) async {
    await show(
      tester,
      NothingDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
    );
    NothingFace box() => tester
        .widget<NothingSurface>(
          find
              .descendant(
                of: find.byType(NothingDateField),
                matching: find.byType(NothingSurface),
              )
              .first,
        )
        .face;
    final rest = box();
    await _tab(tester);
    expect(box(), isNot(rest));
    // Past the month, the day and the year.
    await _tab(tester, 3);
    expect(_face(tester, find.byType(NothingIcon)).focus, 1);
    expect(box(), rest);
  }, variant: _mac);

  testWidgets("a letter in a button that is on takes the icon's colour", (
    tester,
  ) async {
    final theme = NothingThemeData.light();
    await show(
      tester,
      theme: theme,
      NothingIconButton.plain(
        icon: const Text('B'),
        semanticLabel: 'Bold',
        isSelected: true,
        onPressed: () {},
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('B'))).style.color,
      theme.colors.onMain,
    );
  });

  testWidgets('a question under the pointer keeps the corners of its group', (
    tester,
  ) async {
    await show(
      tester,
      NothingAccordion<String>(
        children: [
          for (final title in ['Delivery', 'Returns'])
            NothingDisclosure(title: Text(title), child: const Text('Soon')),
        ],
      ),
    );
    final corners = _face(tester, find.text('Delivery')).corners!;
    expect(corners.topLeft.x, greaterThan(corners.bottomLeft.x));
  });

  testWidgets('a row of an action sheet stays within its round corners', (
    tester,
  ) async {
    await show(
      tester,
      NothingActionSheet(
        actions: [NothingSheetAction('Pin', onPressed: () {})],
        onCancel: () {},
      ),
    );
    final row = tester.getRect(
      find
          .ancestor(of: find.text('Pin'), matching: find.byType(NothingSurface))
          .first,
    );
    final sheet = tester.getRect(
      find
          .ancestor(of: find.text('Pin'), matching: find.byType(NothingSurface))
          .at(1),
    );
    expect(row.left - sheet.left, 6);
    expect(sheet.right - row.right, 6);
  });

  testWidgets('a cell picked with the keys has the only ring of its map', (
    tester,
  ) async {
    await show(
      tester,
      const NothingHeatmap(
        semanticLabel: 'Visits',
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['9', '12'],
        values: [
          [2, 8],
          [4, 7],
        ],
      ),
    );
    await _tab(tester);
    final frame = find.byWidgetPredicate(
      (w) => '${w.runtimeType}' == 'NothingPlotFocus',
    );
    expect(frame, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(frame, findsNothing);
  }, variant: _mac);

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('the figures of a time stand as one, ${platform.name}', (
      tester,
    ) async {
      await show(
        tester,
        NothingTimeField(
          value: const NothingTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      );
      final field = tester.getRect(find.byType(NothingTimeField));
      final hour = tester.getRect(find.text('9'));
      final colon = tester.getRect(find.textContaining(':'));
      final minute = tester.getRect(find.text('30'));
      expect(colon.left - hour.right, lessThan(5));
      expect(minute.left - colon.right, lessThan(5));
      expect(hour.left - field.left, inInclusiveRange(12, 18));
    }, variant: TargetPlatformVariant.only(platform));
  }

  // The ring of focus is 2 wide, its inner edge [NothingFace.focusGap] out.
  testWidgets('the ring of a tab is clear of the line under it, and so is a '
      'press', (tester) async {
    await show(
      tester,
      NothingTabBar(
        tabs: const [
          NothingTab(label: 'Tasks'),
          NothingTab(label: 'Files'),
        ],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    );
    await _tab(tester);
    final words = find.text('Tasks');
    final face = _face(tester, words);
    expect(face.focus, 1);
    final piece = tester.getRect(
      find.ancestor(of: words, matching: find.byType(NothingSurface)).first,
    );
    final line = tester.getRect(find.byType(NothingTabBar)).bottom - 1.5;
    expect(line - piece.bottom, greaterThanOrEqualTo(2));
    expect(
      line - piece.inflate(face.focusGap + 2).bottom,
      greaterThanOrEqualTo(3),
    );
  }, variant: _mac);

  testWidgets('the ring of a column that sorts is clear of its name and of the '
      'line under it', (tester) async {
    final table = NothingDataTableController<String>(
      rows: const ['Ink', 'Paper'],
      rowKey: (row) => row,
      columns: [
        NothingDataColumn(id: 'item', label: 'Item', sortKey: (row) => row),
      ],
    );
    addTearDown(table.dispose);
    await show(
      tester,
      NothingDataTable<String>(
        controller: table,
        selectable: false,
        cellBuilder: (_, row, _) => Text(row),
      ),
    );
    await _tab(tester);
    final words = find.text('Item');
    final face = _face(tester, words);
    expect(face.focus, 1);
    final ring = tester
        .getRect(
          find.ancestor(of: words, matching: find.byType(NothingSurface)).first,
        )
        .inflate(face.focusGap);
    expect(tester.getRect(words).left - ring.left, greaterThanOrEqualTo(4));
    final heads = tester.getRect(
      find
          .ancestor(
            of: words,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration as BoxDecoration).border != null,
            ),
          )
          .first,
    );
    // The ring is 2 wide, and the line 1.
    expect(heads.bottom - 1 - ring.bottom - 2, greaterThanOrEqualTo(3));
  }, variant: _mac);

  for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
    testWidgets('the cross of what failed is seen on its disc, '
        '${theme.colors.brightness.name}', (tester) async {
      await show(
        tester,
        theme: theme,
        const NothingWorkMark(state: NothingWorkState.failed, size: 60),
      );
      final mark = tester.getRect(find.byType(NothingWorkMark));
      final cross = _light(await pixel(tester, mark.center));
      final disc = _light(
        await pixel(tester, mark.center + const Offset(0, 22)),
      );
      final most = cross > disc ? cross : disc;
      final least = cross > disc ? disc : cross;
      expect((most + 0.05) / (least + 0.05), greaterThan(3));
    });
  }
}
