// Every part in use: under a pointer, with the keyboard on it, and open.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/src/parts/popover.dart' show WeFloating;
import 'package:we_design_ui/src/parts/row_face.dart' show WeRowArrow;
import 'package:we_design_ui/src/parts/select.dart' show WeMenuRow;
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

void _nothing() {}

void _any(Object _) {}

// A mouse that rests on [at].
Future<TestGesture> _over(WidgetTester tester, Finder at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(at));
  await tester.pumpAndSettle();
  return mouse;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// The piece [words] stand on.
Finder _piece(Finder words) =>
    find.ancestor(of: words, matching: find.byType(WeSurface)).first;

// The corners of the row that reads [words], as it is drawn.
RRect _row(WidgetTester tester, String words) {
  final piece = _piece(find.text(words));
  return tester.widget<WeSurface>(piece).face.boxIn(tester.getRect(piece));
}

// The outside of the line of focus under [at].
Rect _ring(WidgetTester tester, Finder at) {
  final piece = find.descendant(
    of: at,
    matching: find.byWidgetPredicate((w) => w is WeSurface && w.face.focus),
    matchRoot: true,
  );
  final face = tester.widget<WeSurface>(piece).face;
  return tester.getRect(piece).inflate(face.focusGap + 2);
}

double _apart(Color a, Color b) => [
  a.r - b.r,
  a.g - b.g,
  a.b - b.b,
].map((d) => d.abs()).reduce((a, b) => a > b ? a : b);

// What the window shows, as bytes of red, green, blue and opacity.
Future<ByteData> _seen(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final size = tester.view.physicalSize;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  }))!;
}

// The colour at [x], [y] in [picture], which is [wide].
Color _colorIn(ByteData picture, int wide, double x, double y) {
  final i = (y.floor() * wide + x.floor()) * 4;
  return Color.fromARGB(
    picture.getUint8(i + 3),
    picture.getUint8(i),
    picture.getUint8(i + 1),
    picture.getUint8(i + 2),
  );
}

Future<Color> _pixel(WidgetTester tester, Offset at) async => _colorIn(
  await _seen(tester),
  tester.view.physicalSize.width.toInt(),
  at.dx,
  at.dy,
);

WeTree<String> _tree(WidgetTester tester, {String? selected}) {
  final controller = WeTreeController<String>(
    roots: const ['Signs', 'Maps', 'Prints'],
    childrenOf: (node) => const [],
  );
  if (selected != null) controller.select(selected);
  addTearDown(controller.dispose);
  return WeTree(controller: controller, labelOf: (node) => node);
}

WeDataTable<String> _table(WidgetTester tester, {String? selected}) {
  final controller = WeDataTableController<String>(
    rows: const ['Signs', 'Maps', 'Prints'],
    rowKey: (item) => item,
    columns: const [WeDataColumn(id: 'item', label: 'Item')],
  );
  if (selected != null) controller.toggle(selected);
  addTearDown(controller.dispose);
  return WeDataTable(
    controller: controller,
    selectable: true,
    cellBuilder: (context, item, column) => Text(item),
  );
}

void main() {
  for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
    final c = theme.colors;
    final name = c.brightness.name;

    testWidgets('a chosen row never has the colour of the page, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        WeListGroup(
          children: [
            for (final label in ['Signs', 'Maps'])
              WeListTile(
                selected: label == 'Signs',
                title: Text(label),
                onTap: _nothing,
              ),
          ],
        ),
      );
      Future<Color> ground() => pixel(
        tester,
        tester.getRect(find.text('Signs')).centerRight + const Offset(20, 0),
      );
      expect(_apart(await ground(), c.page), greaterThan(0.024));
      final mouse = await _over(tester, find.text('Signs'));
      expect(_apart(await ground(), c.page), greaterThan(0.024));
      await mouse.removePointer();
    });
  }

  testWidgets('a chosen row keeps to the corners of its block', (tester) async {
    for (final rows in [
      _tree(tester, selected: 'Prints'),
      _table(tester, selected: 'Prints'),
    ]) {
      await show(tester, WeListGroup(children: [rows]));
      final block = tester.getRect(find.byType(WeListGroup));
      final corner = await pixel(
        tester,
        block.bottomLeft + const Offset(0.5, -0.5),
      );
      expect(corner.a, lessThan(0.2), reason: '${rows.runtimeType}');
      final row = _row(tester, 'Prints');
      expect(row.blRadius.x, 8);
      expect(row.brRadius.x, 8);
      expect(row.tlRadius.x, 0);
    }
  });

  testWidgets('a row between two others has square corners', (tester) async {
    await show(
      tester,
      Column(
        spacing: 12,
        children: [
          WeAccordion<String>(
            children: [
              for (final title in ['Returns', 'Repairs', 'Prices'])
                WeDisclosure(
                  value: title,
                  title: Text(title),
                  child: const Text('Within thirty days.'),
                ),
            ],
          ),
          WeListGroup(
            children: [
              WeAnimatedRows<String>(
                items: const ['Passport', 'Charger', 'Book'],
                itemBuilder: (context, item) =>
                    WeListTile(title: Text(item), onTap: _nothing),
              ),
            ],
          ),
        ],
      ),
    );
    for (final (first, middle, last) in [
      ('Returns', 'Repairs', 'Prices'),
      ('Passport', 'Charger', 'Book'),
    ]) {
      expect(_row(tester, first).tlRadius.x, 8, reason: first);
      expect(_row(tester, first).blRadius.x, 0, reason: first);
      expect(_row(tester, middle).tlRadius.x, 0, reason: middle);
      expect(_row(tester, middle).blRadius.x, 0, reason: middle);
      expect(_row(tester, last).tlRadius.x, 0, reason: last);
      expect(_row(tester, last).blRadius.x, 8, reason: last);
    }
    // Open, the last one goes on under its row.
    await tester.tap(find.text('Prices'));
    await tester.pumpAndSettle();
    expect(_row(tester, 'Prices').blRadius.x, 0);
  });

  testWidgets("a menu's pointer and its keys are at one row", (tester) async {
    await show(
      tester,
      WeMenu(
        entries: [
          for (final label in ['Rename', 'Copy', 'Delete'])
            WeMenuEntry(label: label, onPressed: _nothing),
        ],
        builder: (context, anchor) => WeButton(
          autofocus: true,
          onPressed: anchor.toggle,
          child: const Text('Open'),
        ),
      ),
    );
    await _key(tester, LogicalKeyboardKey.enter);
    List<String> at() => [
      for (final label in ['Rename', 'Copy', 'Delete'])
        if (find
            .descendant(
              of: find.widgetWithText(WeMenuRow, label),
              matching: find.byWidgetPredicate(
                (w) => w is WeSurface && (w.face.veil?.a ?? 0) > 0,
              ),
            )
            .evaluate()
            .isNotEmpty)
          label,
    ];
    final mouse = await _over(tester, find.text('Rename'));
    expect(at(), ['Rename']);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(at(), ['Copy']);
    await mouse.moveTo(tester.getCenter(find.text('Delete')));
    await tester.pumpAndSettle();
    expect(at(), ['Delete']);
    await mouse.removePointer();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('each half of a split button keeps to itself', (tester) async {
    await show(
      tester,
      const WeSplitButton(
        label: 'Send',
        onPressed: _nothing,
        actions: [WeSplitAction(label: 'Send later', onPressed: _nothing)],
      ),
    );
    final button = tester.getRect(find.byType(WeSplitButton));
    final words = _row(tester, 'Send');
    expect(words.tlRadius.x, 8);
    expect(words.trRadius.x, 0, reason: 'the arrow goes on beside it');
    for (var i = 0; i < 2; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
      final ring = _ring(tester, find.byType(WeSplitButton));
      expect(button.contains(ring.topLeft), isTrue);
      expect(button.contains(ring.bottomRight), isTrue);
    }
  });

  testWidgets('the line of focus touches nothing beside it', (tester) async {
    // A page's number and the open one beside it.
    await show(
      tester,
      width: 500,
      WePagination(page: 0, pageCount: 3, onChanged: (_) {}),
    );
    for (var i = 0; i < 8; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
      final ring = _ring(tester, find.byType(WePagination));
      if (!ring.contains(tester.getCenter(find.text('2')))) continue;
      expect(
        ring.left - tester.getRect(_piece(find.text('1'))).right,
        greaterThanOrEqualTo(3),
      );
      break;
    }

    // The slices of a ring.
    await show(
      tester,
      width: 500,
      const WeDonutChart(
        key: ValueKey('ring'),
        semanticLabel: 'Hours',
        slices: [
          WePieSlice(label: 'Studio', value: 3),
          WePieSlice(label: 'Field', value: 1),
        ],
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_ring(tester, find.byType(WeDonutChart)).width, 188);

    // The dot and the figure of a part.
    await show(
      tester,
      width: 500,
      const WeMeter.parts(
        [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
        total: 256,
        freeLabel: 'Free',
        semanticLabel: 'Storage',
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final part = tester.getRect(_piece(find.text('Photos')));
    expect(
      _ring(tester, find.byType(WeMeter)).left,
      lessThanOrEqualTo(part.left - 6),
    );

    // The arrow after a step of a path.
    await show(
      tester,
      const WeBreadcrumb(
        crumbs: [
          WeCrumb(label: 'Projects', onPressed: _nothing),
          WeCrumb(label: 'Studio map'),
        ],
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final step = _ring(tester, find.byType(WeBreadcrumb));
    expect(
      tester.getRect(find.byType(WeRowArrow)).left - step.right,
      greaterThanOrEqualTo(1),
    );

    // What says more about a button.
    await show(
      tester,
      const Padding(
        padding: EdgeInsets.all(80),
        child: WeTooltip(
          message: 'Bold',
          child: WeIconButton(
            icon: Text('B'),
            semanticLabel: 'Bold',
            onPressed: _nothing,
          ),
        ),
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_piece(find.text('Bold'))).top -
          _ring(tester, find.byType(WeIconButton)).bottom,
      greaterThanOrEqualTo(2),
    );
  });

  testWidgets("a field's name stands clear of what is beside it", (
    tester,
  ) async {
    for (final name in ['Project name', 'Parcel weight in kilograms']) {
      await show(
        tester,
        width: 500,
        WeListGroup(children: [WeTextField(labelText: name)]),
      );
      final words = tester.getRect(find.text(name));
      final entry = tester.getRect(find.byType(EditableText));
      // Beside it, or over it where it is too long for that.
      if (words.bottom <= entry.top) continue;
      expect(entry.left - words.right, greaterThanOrEqualTo(8), reason: name);
    }
  });

  testWidgets("what stands beside a line keeps to it under the field's name", (
    tester,
  ) async {
    final words = TextEditingController(text: '12');
    addTearDown(words.dispose);
    await show(
      tester,
      WeTextField(
        labelText: 'Weight of the whole parcel and its box',
        controller: words,
        prefixText: 'about',
        suffixText: 'kg',
        trailing: const WeFieldButton(
          icon: WeIcon(WeIcons.close),
          semanticLabel: 'Clear',
          onPressed: _nothing,
        ),
      ),
      width: 260,
    );
    final line = tester.getRect(find.byType(EditableText)).center.dy;
    expect(
      tester
          .getRect(find.text('Weight of the whole parcel and its box'))
          .bottom,
      lessThan(line),
      reason: 'the name stands over it',
    );
    for (final beside in [
      find.textContaining('about'),
      find.textContaining('kg'),
      find.byType(WeIcon),
    ]) {
      expect(tester.getRect(beside).center.dy, closeTo(line, 0.5));
    }
  });

  testWidgets(
    'the signs at the ends of the fields end in one line',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 300);
      addTearDown(tester.view.reset);
      final words = TextEditingController(text: '12');
      addTearDown(words.dispose);
      final day = DateTime(2026, 11, 20);
      final fields = <String, Widget>{
        'select': WeSelect<String>(
          items: const [WeSelectItem(value: 'Studio', label: 'Studio')],
          value: 'Studio',
          onChanged: (_) {},
        ),
        'combobox': WeCombobox<String>(
          options: const ['Studio'],
          displayStringForOption: (option) => option,
          value: 'Studio',
          onSelected: (_) {},
        ),
        'date picker': WeDatePicker(
          value: day,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
        'date field': WeDateField(value: day, onChanged: (_) {}),
        'time field': WeTimeField(
          value: const WeTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
        'number field': WeNumberField(value: 3, onChanged: (_) {}),
        'password field': WePasswordField(controller: words),
      };
      final ends = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        await show(tester, field, width: 320);
        final box = tester.getRect(find.byWidget(field));
        final picture = await _seen(tester);
        Color at(double x, double y) => _colorIn(picture, 400, x, y);
        final ground = at(box.right - 4, box.center.dy);
        var end = 5.0;
        while (end < 60 &&
            [
              for (var y = -9.0; y <= 9; y++)
                at(box.right - end, box.center.dy + y),
            ].every((color) => _apart(color, ground) < 0.06)) {
          end++;
        }
        ends[name] = end - 1;
      }
      for (final MapEntry(key: name, value: end) in ends.entries) {
        expect(end, closeTo(18, 1.5), reason: '$name: $ends');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets("in a narrow window a time's wheels are as wide as a month", (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final wide = <double>[];
    for (final field in <Widget>[
      WeDateField(value: DateTime(2026, 11, 20), onChanged: (_) {}),
      WeTimeField(
        value: const WeTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    ]) {
      await show(tester, field, width: 402);
      await tester.tap(find.byType(WeFieldButton));
      await tester.pumpAndSettle();
      final open = find.ancestor(
        of: find.byType(SingleChildScrollView).last,
        matching: find.byType(WeFloating),
      );
      wide.add(tester.getSize(open).width);
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
    }
    expect(wide.last, closeTo(wide.first, 1));
    expect(wide.last, closeTo(402, 16));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the line of focus in a row is as round as the block', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);
    await show(
      tester,
      const WeListGroup(
        inset: true,
        children: [
          WeTextField(labelText: 'Amount', errorText: 'At most 8 figures'),
          WeTextField(
            key: ValueKey('note'),
            labelText: 'Note',
            autofocus: true,
            helperText: 'Only you see it.',
          ),
          WeListTile(title: Text('Receipts'), onTap: _nothing),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final field = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey('note')),
            matching: find.byType(WeSurface),
          )
          .first,
    );
    final picture = await _seen(tester);
    final wide = tester.view.physicalSize.width ~/ 1;
    Color at(Offset place) => _colorIn(picture, wide, place.dx, place.dy);
    // Where the line runs through a corner as round as the block's: it is as
    // firm there as at the side, and not cut away.
    final line = at(field.topLeft + Offset(0.5, field.height / 2));
    final corner = at(field.topLeft + const Offset(3.2, 3.2));
    expect(_apart(corner, line), lessThan(0.2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("the line of focus on a wheel keeps to the band's edge", (
    tester,
  ) async {
    await show(
      tester,
      WeWheelPicker(
        columns: [WeWheelColumn(itemCount: 9, itemLabel: (index) => '$index')],
        selection: const [1],
        autofocus: true,
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    final wheel = find.byType(WeWheelPicker);
    final band = tester.getRect(
      find.descendant(of: wheel, matching: find.byType(WeSurface)).first,
    );
    final line = _ring(tester, wheel);
    expect(line.left - band.left, closeTo(line.top - band.top, 0.5));
    expect(band.right - line.right, closeTo(line.top - band.top, 0.5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a button in a field has the one line of focus', (tester) async {
    await show(
      tester,
      WeTimeField(
        value: const WeTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
      width: 320,
    );
    final lines = find.descendant(
      of: find.byType(WeTimeField),
      matching: find.byWidgetPredicate((w) => w is WeSurface && w.face.focus),
    );
    final button = find.byType(WeFieldButton);
    await _key(tester, LogicalKeyboardKey.tab);
    expect(lines, findsOneWidget);
    for (var i = 0; i < 4; i++) {
      if (Focus.of(tester.element(find.byType(WeIcon).last)).hasFocus) break;
      await _key(tester, LogicalKeyboardKey.tab);
    }
    expect(lines, findsOneWidget);
    expect(
      find.descendant(of: button, matching: lines),
      findsOneWidget,
      reason: 'the button has it',
    );
  });

  testWidgets('a letter in a round button takes its colour', (tester) async {
    await show(
      tester,
      const WeIconButton(
        icon: Text('B'),
        semanticLabel: 'Bold',
        isSelected: true,
        onPressed: _nothing,
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('B'))).style.color,
      WeThemeData.dark().colors.accent,
    );
  });

  testWidgets('a sheet of actions leaves its button in sight at a desk', (
    tester,
  ) async {
    await show(
      tester,
      Padding(
        padding: const EdgeInsets.all(40),
        child: Builder(
          builder: (context) => WeButton(
            onPressed: () => showWeActionSheet(
              context: context,
              actions: const [
                WeSheetAction('Duplicate', onPressed: _nothing),
                WeSheetAction('Delete', onPressed: _nothing),
              ],
            ),
            child: const Text('Actions'),
          ),
        ),
      ),
    );
    final button = tester.getRect(find.byType(WeButton));
    Rect menu() => tester.getRect(find.widgetWithText(WeMenuRow, 'Duplicate'));
    await tester.tap(find.byType(WeButton), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(menu().top, greaterThanOrEqualTo(button.bottom + 4));
    expect(menu().left, moreOrLessEquals(button.left, epsilon: 1));
    await _key(tester, LogicalKeyboardKey.escape);
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(menu().top, greaterThanOrEqualTo(button.bottom + 4));
  });

  testWidgets('the line of focus shows on a dark shade', (tester) async {
    await show(
      tester,
      theme: WeThemeData.light(),
      WeColorPicker(value: const Color(0xFF101010), onChanged: (_) {}),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final ring = _ring(tester, find.byType(WeColorPicker));
    final line = await pixel(tester, ring.centerRight - const Offset(1, 0));
    expect(line.r, greaterThan(0.8));
  });

  testWidgets("the line of focus round a board's first card is whole", (
    tester,
  ) async {
    await show(
      tester,
      width: 600,
      SizedBox(
        height: 400,
        child: WeBoard<String>(
          columns: const [
            RawBoardColumn(id: 'todo', label: 'To do', items: ['Book a room']),
          ],
          labelOf: (item) => item,
          onMove: (_) {},
          itemBuilder: (context, item) => Text(item),
        ),
      ),
    );
    final list = find
        .ancestor(
          of: find.text('Book a room'),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(
      tester.getRect(_piece(find.text('Book a room'))).top -
          tester.getRect(list).top,
      greaterThanOrEqualTo(4),
    );
  });

  test("one's own words can be read in every set of colours", () {
    for (final colors in const [
      WeColors.light,
      WeColors.dark,
      WeColors.careLight,
      WeColors.careDark,
    ]) {
      final ground = colors.lightGreen;
      final ink = Color.alphaBlend(const Color(0xE6000000), ground);
      expect(
        (ground.computeLuminance() + 0.05) / (ink.computeLuminance() + 0.05),
        greaterThanOrEqualTo(7),
        reason: '$colors',
      );
    }
  });

  testWidgets(
    'the row the arrow keys are at is greyer than one under a pointer',
    (tester) async {
      for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
        Future<Color> row(Set<WidgetState> states) async {
          await show(
            tester,
            theme: theme,
            ColoredBox(
              color: theme.colors.raised,
              child: WeMenuRow(states: states, label: const Text('Lima')),
            ),
          );
          return pixel(
            tester,
            tester.getRect(find.byType(WeMenuRow)).centerRight -
                const Offset(8, 0),
          );
        }

        final rest = await row({});
        final over = _apart(await row({WidgetState.hovered}), rest);
        final keys = _apart(await row({WidgetState.focused}), rest);
        expect(over, greaterThan(0.03));
        expect(keys, greaterThan(over + 0.03));
      }
    },
  );

  testWidgets('a button of a group answers a pointer as a button does', (
    tester,
  ) async {
    for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
      await show(
        tester,
        theme: theme,
        Padding(
          padding: const EdgeInsets.all(20),
          child: WeButtonGroup(
            items: [
              for (final label in ['Copy', 'Paste'])
                WeButtonGroupItem(label: label, onPressed: _nothing),
            ],
          ),
        ),
      );
      Offset beside(String words) =>
          tester.getRect(find.text(words)).centerLeft - const Offset(6, 0);
      final rest = await pixel(tester, beside('Copy'));
      final mouse = await _over(tester, find.text('Copy'));
      // The group is shown alone, on nothing: its tones are opacities.
      expect(
        (await pixel(tester, beside('Copy'))).a,
        greaterThan(rest.a + 0.01),
      );
      expect(await pixel(tester, beside('Paste')), rest);
      await mouse.removePointer();
    }
  });

  testWidgets('a place at the side answers a pointer, one in a bar does not', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const places = [
      WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
      WeDestination(icon: WeIcon(WeIcons.checklist), label: 'Tasks'),
    ];
    const app = WeScaffold(
      destinations: places,
      selectedIndex: 0,
      onDestinationSelected: _any,
      body: SizedBox(),
    );
    for (final brightness in Brightness.values) {
      for (final (width, answers, child) in const [
        (800.0, true, app),
        (402.0, false, app),
        (
          800.0,
          true,
          Align(
            alignment: Alignment.topLeft,
            child: WeNavigationRail(
              destinations: places,
              selectedIndex: 0,
              onDestinationSelected: _any,
            ),
          ),
        ),
      ]) {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpWidget(WeApp(brightness: brightness, home: child));
        await tester.pumpAndSettle();
        Offset beside(String words) =>
            tester.getRect(find.text(words)).centerLeft - const Offset(6, 0);
        final rest = await _pixel(tester, beside('Tasks'));
        final mouse = await _over(tester, find.text('Tasks'));
        expect(
          _apart(await _pixel(tester, beside('Tasks')), rest),
          answers ? greaterThan(0.01) : 0,
          reason: '${child.runtimeType}, ${brightness.name}, $width',
        );
        expect(await _pixel(tester, beside('Today')), rest);
        await mouse.removePointer();
      }
    }
  });

  testWidgets('a row under a pointer keeps to the corners of its palette', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    const commands = [
      WeCommand(label: 'Review note', onPressed: _nothing),
      WeCommand(label: 'Reset note', onPressed: _nothing),
    ];
    for (final opened in [false, true]) {
      await tester.pumpWidget(
        WeApp(
          key: ValueKey(opened),
          home: Center(
            child: opened
                ? const Text('Page')
                : const WeCommandPalette(commands: commands),
          ),
        ),
      );
      if (opened) {
        showWeCommandPalette(
          tester.element(find.text('Page')),
          commands: commands,
        ).ignore();
      }
      await tester.pumpAndSettle();
      final last = find.text('Reset note');
      final whole = tester.getRect(
        find.ancestor(of: last, matching: find.byType(WeSurface)).last,
      );
      final corners = [
        whole.bottomLeft + const Offset(1, -1),
        whole.bottomRight + const Offset(-1, -1),
      ];
      final beside = tester.getRect(last).centerLeft - const Offset(6, 0);
      final rest = [for (final at in corners) await _pixel(tester, at)];
      final paper = await _pixel(tester, beside);
      final mouse = await _over(tester, last);
      expect(await _pixel(tester, beside), isNot(paper));
      expect([for (final at in corners) await _pixel(tester, at)], rest);
      await mouse.removePointer();
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("a dial's marks are as dark as the long ones of a ruler", (
    tester,
  ) async {
    await show(
      tester,
      theme: WeThemeData.dark(),
      const WeDialPicker(value: 40, semanticLabel: 'Heat', onChanged: _any),
    );
    expect(
      find
          .descendant(
            of: find.byType(WeDialPicker),
            matching: find.byType(CustomPaint),
          )
          .first,
      paints
        ..arc()
        ..arc()
        ..line(color: WeColors.dark.inkFaint),
    );
  });

  testWidgets('the line of focus round a square corner is square', (
    tester,
  ) async {
    await show(
      tester,
      const Padding(
        padding: EdgeInsets.all(20),
        child: WeButton(
          onPressed: _nothing,
          style: WeStyle(
            borderRadius: WidgetStatePropertyAll(BorderRadius.zero),
          ),
          child: Text('Send'),
        ),
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final ring = _ring(tester, find.byType(WeButton));
    final corner = await pixel(tester, ring.topLeft + const Offset(0.5, 0.5));
    expect(corner.a, greaterThan(0.9));
  });
}
