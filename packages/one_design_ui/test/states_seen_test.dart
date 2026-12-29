// What a pointer, a press and the keyboard do to a part is seen on every ground it
// stands on, once, and in its own box.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

Future<Color> pixel(WidgetTester tester, Offset place) async =>
    colorAt(tester, await seen(tester), place);

final _mac = TargetPlatformVariant.only(TargetPlatform.macOS);

double _light(Color color) => color.computeLuminance();

// The piece nearest round [inner].
OneFace _face(WidgetTester tester, Finder inner) => tester
    .widget<OneSurface>(
      find.ancestor(of: inner, matching: find.byType(OneSurface)).first,
    )
    .face;

// On the page: what is shown alone has none behind it.
Widget _page(OneThemeData theme, Widget child) => ColoredBox(
  color: theme.colors.page,
  child: Padding(padding: const EdgeInsets.all(20), child: child),
);

// How far from [ground] in light the farthest point is on the way from [from],
// [steps] steps of [step].
Future<double> _farthest(
  WidgetTester tester,
  Color ground,
  Offset from,
  Offset step, {
  int steps = 8,
}) async {
  final picture = await seen(tester);
  var most = 0.0;
  for (var i = 0; i < steps; i++) {
    final at = colorAt(tester, picture, from + step * i.toDouble());
    final far = (_light(at) - _light(ground)).abs();
    if (far > most) most = far;
  }
  return most;
}

Future<void> _tab(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(oneLoadFonts);

  for (final theme in [OneThemeData.light(), OneThemeData.dark()]) {
    final c = theme.colors;
    final name = c.brightness.name;

    testWidgets('a row under the pointer is neither the card nor the page, '
        '$name', (tester) async {
      await show(
        tester,
        theme: theme,
        OneListGroup(
          children: [
            OneListTile(title: const Text('Hang the signs'), onTap: () {}),
            OneListTile(title: const Text('Print the map'), onTap: () {}),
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
        OneListGroup(
          children: [
            OneListTile(
              selected: true,
              title: const Text('Hang the signs'),
              onTap: () {},
            ),
          ],
        ),
      );
      await _tab(tester);
      final row = tester.getRect(find.byType(OneListTile));
      expect(
        await _farthest(tester, c.card, row.centerLeft, const Offset(1, 0)),
        greaterThan(0.5),
      );
    }, variant: _mac);
  }

  testWidgets('the ring stays off what stands beside its piece', (
    tester,
  ) async {
    final theme = OneThemeData.light();
    final c = theme.colors;
    for (final (part, piece) in <(Widget, Finder)>[
      (
        OneToolbar(
          children: [
            OneIconButton.plain(
              icon: const Text('B'),
              semanticLabel: 'Bold',
              onPressed: () {},
            ),
            OneIconButton.plain(
              icon: const Text('I'),
              semanticLabel: 'Italic',
              onPressed: () {},
            ),
          ],
        ),
        find.text('B'),
      ),
      (
        OneButtonGroup(
          items: [
            OneButtonGroupItem(label: 'Day', onPressed: () {}),
            OneButtonGroupItem(label: 'Week', onPressed: () {}),
          ],
        ),
        find.text('Day'),
      ),
    ]) {
      await show(tester, theme: theme, part);
      await _tab(tester);
      final box = tester.getRect(
        find.ancestor(of: piece, matching: find.byType(OneSurface)).first,
      );
      expect(_face(tester, piece).line, 1);
      for (final (from, seen) in [
        (box.centerRight - const Offset(7, 0), greaterThan(0.6)),
        (box.centerRight, lessThan(0.3)),
      ]) {
        expect(
          await _farthest(tester, c.card, from, const Offset(1, 0), steps: 6),
          seen,
          reason: '$part',
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: _mac);

  testWidgets('the ring round the first card of a column is whole', (
    tester,
  ) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      width: 600,
      SizedBox(
        height: 300,
        child: OneBoard<String>(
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
            matching: find.byType(OneSurface),
          )
          .first,
    );
    for (final (from, step) in [
      (card.topCenter, const Offset(0, 1)),
      (card.bottomCenter, const Offset(0, -1)),
      (card.centerLeft, const Offset(1, 0)),
      (card.centerRight, const Offset(-1, 0)),
    ]) {
      expect(
        await _farthest(tester, theme.colors.card, from + step / 2, step),
        greaterThan(0.6),
        reason: '$step in $card',
      );
    }
  }, variant: _mac);

  testWidgets('the ring round a pie chart is clear of it', (tester) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      _page(
        theme,
        const OneDonutChart(
          semanticLabel: 'Budget',
          legend: false,
          slices: [
            OnePieSlice(label: 'Print', value: 3),
            OnePieSlice(label: 'Travel', value: 1),
          ],
        ),
      ),
    );
    await _tab(tester);
    final chart = tester.getRect(
      find
          .descendant(
            of: find.byType(OneDonutChart),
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
      OneSlider(value: 0.4, onChanged: (_) {}),
      OneRangeSlider(values: const OneRangeValues(0.2, 0.7), onChanged: (_) {}),
    ]) {
      await show(tester, slider);
      await _tab(tester);
      final ringed = find.byWidgetPredicate(
        (w) => w is OneSurface && w.face.line == 1,
      );
      expect(ringed, findsOneWidget);
      expect(tester.getSize(ringed).width, lessThan(24));
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: _mac);

  testWidgets("a colour picker's knob in use is seen on any colour", (
    tester,
  ) async {
    await show(
      tester,
      OneColorPicker(value: const Color(0xFF3F8F8A), onChanged: (_) {}),
    );
    await _tab(tester);
    final rings = [
      for (final piece in tester.widgetList<OneSurface>(
        find.byType(OneSurface),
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
    await show(tester, OneRating(value: 3, onChanged: (_) {}));
    await _tab(tester);
    final faces = tester
        .widgetList<OneSurface>(
          find.descendant(
            of: find.byType(OneRating),
            matching: find.byType(OneSurface),
          ),
        )
        .map((piece) => piece.face);
    expect(faces.where((face) => face.line == 1), hasLength(1));
    expect(faces.where((face) => face.fill.a * face.opacity > 0.01), isEmpty);
  }, variant: _mac);

  testWidgets('a field without a line and a ground has no frame in any state', (
    tester,
  ) async {
    await show(
      tester,
      const OneTextField(
        hintText: 'Write a comment',
        style: OneStyle(
          side: WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
        ),
      ),
    );
    await tester.tap(find.byType(OneTextField));
    await tester.pumpAndSettle();
    final face = _face(tester, find.byType(EditableText));
    expect((face.fill.a, face.line), (0, 0));
    expect(face.rim!.style, BorderStyle.none);
  });

  testWidgets('a button in a field has its ring, and the field no black line', (
    tester,
  ) async {
    await show(
      tester,
      OneDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
    );
    OneFace box() => tester
        .widget<OneSurface>(
          find
              .descendant(
                of: find.byType(OneDateField),
                matching: find.byType(OneSurface),
              )
              .first,
        )
        .face;
    final rest = box();
    await _tab(tester);
    expect(box(), isNot(rest));
    // Past the month, the day and the year.
    await _tab(tester, 3);
    expect(_face(tester, find.byType(OneIcon)).line, 1);
    expect(box(), rest);
  }, variant: _mac);

  testWidgets("a letter in a button that is on takes the icon's colour", (
    tester,
  ) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      OneIconButton.plain(
        icon: const Text('B'),
        semanticLabel: 'Bold',
        isSelected: true,
        onPressed: () {},
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('B'))).style.color,
      theme.colors.onAccent,
    );
  });

  testWidgets('the ring of a question is as round as a row\'s', (tester) async {
    await show(
      tester,
      OneAccordion<String>(
        children: [
          for (final title in ['Delivery', 'Returns'])
            OneDisclosure(title: Text(title), child: const Text('Soon')),
        ],
      ),
    );
    await _tab(tester);
    final face = _face(tester, find.text('Delivery'));
    expect((face.line, face.radius), (1, 14));
  }, variant: _mac);

  testWidgets('a row of an action sheet goes from side to side of it', (
    tester,
  ) async {
    await show(
      tester,
      OneActionSheet(
        actions: [OneSheetAction('Pin', onPressed: () {})],
        onCancel: () {},
      ),
    );
    final row = tester.getRect(
      find
          .ancestor(of: find.text('Pin'), matching: find.byType(OneSurface))
          .first,
    );
    final sheet = tester.getRect(
      find
          .ancestor(of: find.text('Pin'), matching: find.byType(OneSurface))
          .at(1),
    );
    expect((row.left, row.right), (sheet.left, sheet.right));
    expect(
      tester
          .widget<OneSurface>(
            find
                .ancestor(
                  of: find.text('Pin'),
                  matching: find.byType(OneSurface),
                )
                .first,
          )
          .corners,
      OneRoundedCorners.none,
    );
  });

  testWidgets('the words of a message are as strong as in any field, and the '
      'time under one is quiet', (tester) async {
    final theme = OneThemeData.light();
    final words = TextEditingController(text: 'Hello');
    addTearDown(words.dispose);
    await show(
      tester,
      theme: theme,
      Column(
        children: [
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'Shall we?',
            sender: 'Ada',
            time: DateTime(2026, 6, 18, 9, 30),
          ),
          OneTextField(controller: words, isFloating: true, maxLines: 6),
        ],
      ),
    );
    final style = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(style.fontWeight, FontWeight.w400);
    expect(style.fontVariations, [const FontVariation.weight(400)]);
    TextStyle of(Finder text) =>
        tester.renderObject<RenderParagraph>(text).text.style!;
    final time = of(find.textContaining('30'));
    expect(time.fontWeight, theme.textTheme.caption.fontWeight);
    expect(time.color, theme.colors.inkMuted);
    expect(of(find.text('Ada')).fontWeight!.value, greaterThan(400));
  });

  testWidgets('a press reaches the line of a tag input once', (tester) async {
    await show(
      tester,
      OneTagInput<String>(
        values: const [],
        options: const ['Lima'],
        onChanged: (_) {},
      ),
    );
    final path = [
      for (final entry
          in tester
              .hitTestOnBinding(tester.getCenter(find.byType(EditableText)))
              .path)
        entry.target,
    ];
    expect(path.toSet().length, path.length);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.text('Lima'), findsOneWidget);
    await clear(tester);
  });

  testWidgets('a dial that the keyboard turns has one ring', (tester) async {
    await show(tester, OneDialPicker(value: 40, onChanged: (_) {}));
    await _tab(tester);
    final rings = find.byWidgetPredicate(
      (w) => w is OneSurface && w.face.line == 1,
    );
    expect(rings, findsOneWidget);
    expect(tester.getSize(rings).width, lessThan(30));
  }, variant: _mac);

  testWidgets('the grey under the first word of a path is as wide past it on '
      'both sides', (tester) async {
    await show(
      tester,
      Padding(
        padding: const EdgeInsets.only(left: 20),
        child: OneBreadcrumb(
          crumbs: [
            OneCrumb(label: 'Projects', onPressed: () {}),
            const OneCrumb(label: 'Signs'),
          ],
        ),
      ),
    );
    final before = await seen(tester);
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    addTearDown(pointer.removePointer);
    final word = tester.getRect(find.text('Projects'));
    await pointer.moveTo(word.center);
    await tester.pumpAndSettle();
    final after = await seen(tester);
    for (final x in [word.left - 3, word.right + 2]) {
      expect(
        changed(
          tester,
          before,
          after,
          Rect.fromLTWH(x, word.center.dy - 2, 1, 4),
          least: 8,
        ),
        greaterThan(0),
        reason: '$x',
      );
    }
  }, variant: _mac);

  testWidgets(
    'what is under the pointer is paler than the chosen one beside it',
    (tester) async {
      final theme = OneThemeData.light();
      final c = theme.colors;
      for (final (part, chosen, other) in <(Widget, String, String)>[
        (OnePagination(page: 0, pageCount: 3, onChanged: (_) {}), '1', '2'),
        (
          OneTabBar(
            tabs: const [
              OneTab(label: 'Overview'),
              OneTab(label: 'Activity'),
            ],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
          'Overview',
          'Activity',
        ),
      ]) {
        await show(tester, theme: theme, _page(theme, part));
        final pointer = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await pointer.addPointer(location: Offset.zero);
        final at = tester.getRect(find.text(other));
        await pointer.moveTo(at.center);
        await tester.pumpAndSettle();
        final picture = await seen(tester);
        Color beside(String words) => colorAt(
          tester,
          picture,
          tester.getRect(find.text(words)).centerLeft - const Offset(4, 0),
        );
        final lit = _light(beside(other));
        expect(lit, lessThan(_light(c.page) - 0.02), reason: other);
        expect(lit, greaterThan(_light(beside(chosen)) + 0.02), reason: chosen);
        await pointer.removePointer();
        await tester.pumpWidget(const SizedBox());
      }
    },
    variant: _mac,
  );

  testWidgets('a card under the pointer is lighter than its column', (
    tester,
  ) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      width: 600,
      SizedBox(
        height: 300,
        child: OneBoard<String>(
          columns: const [
            RawBoardColumn(id: 'todo', label: 'To do', items: ['Book a room']),
          ],
          labelOf: (item) => item,
          onMove: (_) {},
          itemBuilder: (context, item) => Text(item),
        ),
      ),
    );
    final card = tester.getRect(
      find
          .ancestor(
            of: find.text('Book a room'),
            matching: find.byType(OneSurface),
          )
          .first,
    );
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    addTearDown(pointer.removePointer);
    await pointer.moveTo(card.center);
    await tester.pumpAndSettle();
    final own = _light(
      await pixel(tester, card.bottomCenter - const Offset(0, 4)),
    );
    final column = _light(
      await pixel(tester, card.bottomCenter + const Offset(0, 12)),
    );
    expect(own, greaterThan(column + 0.05));
  }, variant: _mac);

  testWidgets('of a split button the half under the pointer answers alone', (
    tester,
  ) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      OneSplitButton(
        label: 'Save',
        onPressed: () {},
        actions: [OneSplitAction(label: 'Save a copy', onPressed: () {})],
      ),
    );
    final before = await seen(tester);
    final arrow = tester.getRect(find.byType(OneIcon));
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    addTearDown(pointer.removePointer);
    await pointer.moveTo(tester.getCenter(find.text('Save')));
    await tester.pumpAndSettle();
    expect(
      changed(
        tester,
        before,
        await seen(tester),
        Rect.fromLTRB(arrow.right, arrow.top, arrow.right + 6, arrow.bottom),
        least: 4,
      ),
      0,
    );
  }, variant: _mac);

  testWidgets('the last question, open, has the card under it to its sides', (
    tester,
  ) async {
    await show(
      tester,
      OneAccordion<String>(
        children: [
          for (final title in ['Delivery', 'Returns'])
            OneDisclosure(title: Text(title), child: const Text('Soon')),
        ],
      ),
    );
    OneRoundedCorners corners() => tester
        .widget<OneSurface>(
          find
              .ancestor(
                of: find.text('Returns'),
                matching: find.byType(OneSurface),
              )
              .first,
        )
        .corners;
    expect(corners(), OneRoundedCorners.bottom);
    await tester.tap(find.text('Returns'));
    await tester.pumpAndSettle();
    expect(corners(), OneRoundedCorners.none);
  });

  testWidgets('a name says where letters go: not for a button in its field', (
    tester,
  ) async {
    final theme = OneThemeData.light();
    await show(
      tester,
      theme: theme,
      const OnePasswordField(labelText: 'Password'),
    );
    Color name() => tester
        .renderObject<RenderParagraph>(find.text('Password'))
        .text
        .style!
        .color!;
    await _tab(tester);
    expect(name(), theme.colors.accentInk);
    await _tab(tester);
    expect(_face(tester, find.byType(OneIcon)).line, 1);
    expect(name(), theme.colors.inkMuted);
  }, variant: _mac);

  testWidgets('a cell picked with the keys has the only ring of its map', (
    tester,
  ) async {
    await show(
      tester,
      const OneHeatmap(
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
      (w) => '${w.runtimeType}' == 'OnePlotFocus',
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
        OneTimeField(
          value: const OneTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      );
      final field = tester.getRect(find.byType(OneTimeField));
      final hour = tester.getRect(find.text('9'));
      final colon = tester.getRect(find.textContaining(':'));
      final minute = tester.getRect(find.text('30'));
      expect(colon.left - hour.right, lessThan(5));
      expect(minute.left - colon.right, lessThan(5));
      expect(hour.left - field.left, inInclusiveRange(0, 4));
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('a name stands clear of a control with a box', (tester) async {
    await show(
      tester,
      OneField(
        labelText: 'Priority',
        child: OneSegmentedButton<int>(
          semanticLabel: 'Priority',
          segments: const [
            OneSegment(value: 0, label: 'Low'),
            OneSegment(value: 1, label: 'High'),
          ],
          value: 1,
          onChanged: (_) {},
        ),
      ),
    );
    final name = tester.getRect(find.text('Priority'));
    final box = tester.getRect(find.byType(OneSegmentedButton<int>));
    expect(box.top - name.bottom, greaterThanOrEqualTo(6));
  });

  for (final value in [21.0, 20.5]) {
    testWidgets('the value of a dial stands clear of its figures, $value', (
      tester,
    ) async {
      await show(
        tester,
        OneDialPicker(
          value: value,
          min: 10,
          max: 30,
          step: 0.5,
          semanticLabel: 'Warmth',
          format: (value, _) =>
              '${value == value.roundToDouble() ? value.round() : value} °C',
          onChanged: (_) {},
        ),
      );
      final words = find.descendant(
        of: find.byType(OneDialPicker),
        matching: find.byType(Text),
      );
      final boxes = [
        for (final word in words.evaluate())
          tester.getRect(find.byWidget(word.widget)),
      ]..sort((a, b) => a.height.compareTo(b.height));
      final big = boxes.removeLast();
      expect(boxes, hasLength(5));
      for (final box in boxes) {
        expect(big.overlaps(box), isFalse, reason: '$big over $box');
      }
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('the line between two buttons of a dialog is clear of both, '
        '${direction.name}', (tester) async {
      await show(
        tester,
        direction: direction,
        OneDialog(
          title: const Text('Delete the note?'),
          actions: [
            OneButton(onPressed: () {}, child: const Text('Cancel')),
            OneButton(onPressed: () {}, child: const Text('Delete')),
          ],
        ),
      );
      final line = tester.getRect(
        find.byWidgetPredicate((w) => '${w.runtimeType}' == 'OneSplit'),
      );
      final faces = [
        for (final word in ['Cancel', 'Delete'])
          tester.getRect(
            find
                .ancestor(
                  of: find.text(word),
                  matching: find.byType(OneSurface),
                )
                .first,
          ),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(line.left - faces.first.right, greaterThanOrEqualTo(3));
      expect(faces.last.left - line.right, greaterThanOrEqualTo(3));
    });
  }
}
