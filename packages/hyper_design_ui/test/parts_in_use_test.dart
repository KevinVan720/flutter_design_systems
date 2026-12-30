// Every part in use: under a pointer, with the keyboard on it, and open.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderEditable, RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/face/outline.dart'
    show HyperOutline, HyperRoundedCorners;
import 'package:hyper_design_ui/src/face/ring.dart';
import 'package:hyper_design_ui/src/parts/popover.dart';
import 'package:hyper_design_ui/src/parts/select.dart';

import 'support.dart';

const _desk = Size(1440, 900);

// A mouse that rests on [at].
Future<TestGesture> _over(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await wait(tester);
  return mouse;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await wait(tester);
}

// A place in the face of what reads [words], clear of the words.
Offset _beside(WidgetTester tester, String words) =>
    tester.getRect(find.text(words).last).centerLeft - const Offset(6, 0);

Future<Color> _at(WidgetTester tester, Offset place) async =>
    colorAt(tester, await seen(tester), place);

// The pieces under [at] that have the keyboard's line round them.
List<Rect> _rings(WidgetTester tester, Finder at) => [
  for (final element
      in find
          .descendant(of: at, matching: find.byType(HyperSurface))
          .evaluate())
    if ((element.widget as HyperSurface).face.line > 0)
      tester.getRect(find.byWidget(element.widget)),
];

// The piece that [words] stand on.
HyperSurface _pieceOf(WidgetTester tester, String words) => tester.widget(
  find
      .ancestor(of: find.text(words), matching: find.byType(HyperSurface))
      .first,
);

// Whether a field's box has the line of the caret.
bool _framed(WidgetTester tester, Finder at) => tester
    .widgetList<HyperSurface>(
      find.descendant(of: at, matching: find.byType(HyperSurface)),
    )
    .any((surface) => surface.face.edge != null && surface.face.edgeWidth == 2);

void _nothing() {}

Widget _row(String words, {bool selected = false}) =>
    HyperListTile(title: Text(words), selected: selected, onTap: _nothing);

void main() {
  final colors = HyperThemeData.light().colors;
  final ring = hyperRing(colors, colors.accent);

  testWidgets('what is white on the page stays whiter under a pointer', (
    tester,
  ) async {
    for (final (words, part) in <(String, Widget)>[
      ('Open', HyperChip(label: const Text('Open'), onSelected: (_) {})),
      (
        'Overview',
        HyperTabBar(
          selectedIndex: 0,
          onChanged: (_) {},
          tabs: const [
            HyperTab(label: 'Overview'),
            HyperTab(label: 'Activity'),
          ],
        ),
      ),
      ('Studio', HyperListGroup(children: [_row('Studio'), _row('Guide')])),
    ]) {
      await show(tester, part);
      final mouse = await _over(tester, tester.getCenter(find.text(words)));
      final picture = await seen(tester);
      final page = colorAt(tester, picture, const Offset(390, 800));
      final face = colorAt(tester, picture, _beside(tester, words));
      expect(face.r, greaterThan(page.r + 0.011), reason: words);
      expect(face.r, lessThan(0.985), reason: '$words is under the pointer');
      await mouse.removePointer();
    }
    await clear(tester);
  });

  testWidgets('what is chosen shows more than what is under a pointer', (
    tester,
  ) async {
    const segments = [
      HyperSegment(value: 0, label: 'Studio'),
      HyperSegment(value: 1, label: 'Guide'),
    ];
    for (final theme in [HyperThemeData.light(), HyperThemeData.dark()]) {
      for (final (chosen, other, part) in <(String, String, Widget)>[
        (
          'Studio',
          'Guide',
          HyperListGroup(
            children: [_row('Studio', selected: true), _row('Guide')],
          ),
        ),
        ('1', '2', HyperPagination(page: 0, pageCount: 3, onChanged: (_) {})),
        (
          'Studio',
          'Guide',
          HyperSegmentedButton(segments: segments, value: 0, onChanged: (_) {}),
        ),
        (
          'Studio',
          'Guide',
          HyperToggleGroup(
            options: segments,
            selected: const {0},
            onSelectionChanged: (_) {},
          ),
        ),
        for (final extended in [true, false])
          (
            'Studio',
            'Guide',
            SizedBox(
              height: 300,
              width: extended ? 240 : null,
              child: HyperNavigationRail(
                extended: extended,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: const [
                  HyperDestination(
                    icon: HyperIcon(HyperIcons.home),
                    label: 'Studio',
                  ),
                  HyperDestination(
                    icon: HyperIcon(HyperIcons.time),
                    label: 'Guide',
                  ),
                ],
              ),
            ),
          ),
      ]) {
        await show(tester, part, theme: theme);
        final place = _beside(tester, other);
        final rest = await _at(tester, place);
        final mouse = await _over(tester, tester.getCenter(find.text(other)));
        final picture = await seen(tester);
        final over = colorAt(tester, picture, place);
        final on = colorAt(tester, picture, _beside(tester, chosen));
        final name = '${part.runtimeType}, dark: ${theme.colors.isDark}';
        expect((over.r - rest.r).abs(), greaterThan(0.011), reason: name);
        expect(
          (on.r - rest.r).abs(),
          greaterThan((over.r - rest.r).abs() + 0.011),
          reason: name,
        );
        await mouse.removePointer();
      }
    }
    await clear(tester);
  });

  testWidgets('a place for files has a frame while a file is over it', (
    tester,
  ) async {
    Widget upload({bool dragging = false}) => HyperFileUpload(
      buttonLabel: 'Choose files',
      onPressed: _nothing,
      dragging: dragging,
    );
    final at = find.byType(HyperFileUpload);
    await show(tester, upload());
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_framed(tester, at), isFalse);
    expect(_rings(tester, at), hasLength(1));
    await show(tester, upload(dragging: true));
    expect(_framed(tester, at), isTrue);
    await clear(tester);
  });

  testWidgets(
    'the signs at the ends of the fields end in one line',
    (tester) async {
      final words = TextEditingController(text: '12');
      addTearDown(words.dispose);
      final day = DateTime(2026, 11, 20);
      final fields = <String, Widget>{
        'select': HyperSelect<String>(
          items: const [HyperSelectItem(value: 'Studio', label: 'Studio')],
          value: 'Studio',
          onChanged: (_) {},
        ),
        'combobox': HyperCombobox<String>(
          options: const ['Studio'],
          displayStringForOption: (option) => option,
          value: 'Studio',
          onSelected: (_) {},
        ),
        'date picker': HyperDatePicker(
          value: day,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
        'date field': HyperDateField(value: day, onChanged: (_) {}),
        'time field': HyperTimeField(
          value: const HyperTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
        'number field': HyperNumberField(value: 3, onChanged: (_) {}),
        'password field': HyperPasswordField(controller: words),
      };
      final ends = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        await show(tester, field, width: 320);
        final box = tester.getRect(find.byWidget(field));
        final picture = await seen(tester);
        Color at(double x, double y) => colorAt(tester, picture, Offset(x, y));
        final ground = at(box.right - 4, box.center.dy);
        var end = 5.0;
        while (end < 60 &&
            [
              for (var y = -9.0; y <= 9; y++)
                at(box.right - end, box.center.dy + y),
            ].every((color) => near(color, ground, 0.06))) {
          end++;
        }
        ends[name] = end - 1;
      }
      await clear(tester);
      for (final MapEntry(key: name, value: end) in ends.entries) {
        expect(end, closeTo(16, 1.5), reason: '$name: $ends');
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
    final wide = <double>[];
    for (final field in <Widget>[
      HyperDateField(value: DateTime(2026, 11, 20), onChanged: (_) {}),
      HyperTimeField(
        value: const HyperTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    ]) {
      await show(tester, field, width: 370);
      await tester.tap(find.byType(HyperFieldButton));
      await wait(tester);
      final open = find.ancestor(
        of: find.byType(SingleChildScrollView).last,
        matching: find.byType(HyperFloating),
      );
      wide.add(tester.getSize(open).width);
      await tester.tapAt(const Offset(2, 2));
      await wait(tester);
    }
    await clear(tester);
    expect(wide.last, closeTo(wide.first, 1));
    expect(wide.last, closeTo(370, 16));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a moving row keeps to the corners of its block', (tester) async {
    await show(
      tester,
      HyperListGroup(
        children: [
          HyperAnimatedRows<String>(
            items: const ['Studio', 'Guide', 'Notes'],
            itemBuilder: (context, item) => _row(item),
          ),
        ],
      ),
    );
    for (final (words, corners) in const [
      ('Studio', HyperRoundedCorners.top),
      ('Guide', HyperRoundedCorners.none),
      ('Notes', HyperRoundedCorners.bottom),
    ]) {
      expect(_pieceOf(tester, words).corners, corners, reason: words);
    }
    await clear(tester);
  });

  testWidgets('an open row is square towards what it opens', (tester) async {
    for (final open in [true, false]) {
      await show(
        tester,
        HyperListGroup(
          children: [
            HyperDisclosure(
              key: ValueKey(open),
              initiallyExpanded: open,
              title: const Text('Pickup'),
              child: const Text('At the front desk.'),
            ),
          ],
        ),
      );
      expect(
        _pieceOf(tester, 'Pickup').corners,
        open ? HyperRoundedCorners.top : HyperRoundedCorners.all,
      );
    }
    await clear(tester);
  });

  testWidgets('a card that is held never has the colour of the page', (
    tester,
  ) async {
    await show(tester, HyperListGroup(children: [_row('Studio')]));
    final at = _beside(tester, 'Studio');
    final hold = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    await wait(tester);
    final picture = await seen(tester);
    final page = colorAt(tester, picture, const Offset(390, 800));
    expect(near(colorAt(tester, picture, at), page, 0.03), isFalse);
    await hold.up();
    await clear(tester);
  });

  testWidgets('in a bar the line of focus stays on the piece', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(980, 900);
    addTearDown(tester.view.reset);
    Iterable<HyperSurface> lines() => tester
        .widgetList<HyperSurface>(find.byType(HyperSurface))
        .where((surface) => surface.face.line > 0);
    await tester.pumpWidget(
      HyperApp(
        home: HyperScaffold(
          destinations: [
            for (final label in ['Today', 'Tasks'])
              HyperDestination(
                icon: const HyperIcon(HyperIcons.home),
                label: label,
              ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const SizedBox(),
        ),
      ),
    );
    await wait(tester);
    await _key(tester, LogicalKeyboardKey.tab);
    expect(lines().single.face.lineGap, lessThanOrEqualTo(-2));
    await show(
      tester,
      HyperSegmentedButton<String>(
        segments: const [
          HyperSegment(value: 'Week', label: 'Week'),
          HyperSegment(value: 'Month', label: 'Month'),
        ],
        value: 'Week',
        onChanged: (_) {},
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    expect(lines().single.face.lineGap, lessThanOrEqualTo(-2));
    await clear(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("the line round a message's button keeps off the words", (
    tester,
  ) async {
    await show(
      tester,
      const HyperChatBubble(
        side: HyperChatSide.outgoing,
        text: 'And the map.',
        status: HyperChatStatus.failed,
        onRetry: _nothing,
      ),
    );
    final link = find.byType(HyperLink);
    final piece = tester.getRect(
      find.descendant(of: link, matching: find.byType(HyperSurface)).first,
    );
    final words = tester.getRect(
      find
          .descendant(
            of: find.byType(HyperChatBubble),
            matching: find.byWidgetPredicate(
              (w) => w is Text && w.data != 'And the map.',
            ),
          )
          .first,
    );
    // The line is 2.5 wide, 2.5 from the piece.
    expect(piece.left - words.right, greaterThanOrEqualTo(7));
    await clear(tester);
  });

  testWidgets('the words of a toast stand in its middle', (tester) async {
    late BuildContext page;
    await show(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox(height: 200);
        },
      ),
    );
    showHyperToast(page, const Text('Revision 1 saved'));
    await wait(tester);
    final words = find.text('Revision 1 saved');
    final piece = tester.getRect(
      find.ancestor(of: words, matching: find.byType(HyperSurface)).first,
    );
    expect(tester.getCenter(words).dx, closeTo(piece.center.dx, 0.5));
    await clear(tester);
  });

  testWidgets("a rail's words stand clear of the edge of their piece", (
    tester,
  ) async {
    await show(
      tester,
      SizedBox(
        height: 400,
        child: HyperNavigationRail(
          destinations: const [
            HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
            HyperDestination(
              icon: HyperIcon(HyperIcons.search),
              label: 'Search',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    for (final label in ['Home', 'Search']) {
      final piece = tester.getRect(
        find
            .ancestor(of: find.text(label), matching: find.byType(HyperSurface))
            .first,
      );
      final words = tester.getRect(find.text(label));
      expect(words.left - piece.left, greaterThanOrEqualTo(8), reason: label);
      expect(piece.right - words.right, greaterThanOrEqualTo(8));
    }
    await clear(tester);
  });

  testWidgets('a press in a field of tags reaches its line once', (
    tester,
  ) async {
    await show(
      tester,
      HyperTagInput<String>(
        labelText: 'Labels',
        values: const ['Research'],
        onChanged: (_) {},
      ),
    );
    final line = tester.getCenter(find.byType(EditableText));
    final met = tester.hitTestOnBinding(line).path.map((e) => e.target);
    expect(met.whereType<RenderEditable>(), hasLength(1));
    await tester.tapAt(line);
    await wait(tester);
    expect(_framed(tester, find.byType(HyperTagInput<String>)), isTrue);
    await clear(tester);
  });

  testWidgets('a select and a combobox have one sign', (tester) async {
    await show(
      tester,
      Column(
        children: [
          HyperSelect<String>(
            labelText: 'Stage',
            value: 'Draft',
            items: const [HyperSelectItem(value: 'Draft', label: 'Draft')],
            onChanged: (_) {},
          ),
          HyperCombobox<String>(
            labelText: 'Assignee',
            options: const ['Ana'],
            displayStringForOption: (name) => name,
            onSelected: (_) {},
          ),
        ],
      ),
    );
    final signs = [
      for (final field in [HyperSelect<String>, HyperCombobox<String>])
        tester.element(
          find.descendant(
            of: find.byType(field),
            matching: find.byType(HyperIcon),
          ),
        ),
    ];
    final (select, combobox) = (
      signs.first.widget as HyperIcon,
      signs.last.widget as HyperIcon,
    );
    expect(combobox.icon, select.icon);
    expect((combobox.size, combobox.weight), (select.size, select.weight));
    expect(
      combobox.color ?? IconTheme.of(signs.last).color,
      select.color ?? IconTheme.of(signs.first).color,
    );
    expect(
      tester.getRect(find.byWidget(combobox)).right,
      closeTo(tester.getRect(find.byWidget(select)).right, 0.5),
    );
    await clear(tester);
  });

  testWidgets('a switch keeps its round ends in a theme of small corners', (
    tester,
  ) async {
    double corner(double corners) {
      final face = tester
          .widget<HyperSurface>(
            find
                .descendant(
                  of: find.byKey(ValueKey(corners)),
                  matching: find.byType(HyperSurface),
                )
                .first,
          )
          .face;
      return face.radius;
    }

    for (final corners in [1.0, 0.5, 0.25]) {
      await show(
        tester,
        KeyedSubtree(
          key: ValueKey(corners),
          child: HyperSwitch(value: true, onChanged: (_) {}),
        ),
        theme: HyperThemeData.light(feel: HyperFeel(corners: corners)),
      );
      expect(corner(corners), greaterThanOrEqualTo(14), reason: '$corners');
    }
    await clear(tester);
  });

  testWidgets('a button in a field has the one line round it', (tester) async {
    final at = find.byType(HyperTimeField);
    await show(
      tester,
      HyperTimeField(
        value: const HyperTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
      width: 320,
    );
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_framed(tester, at), isTrue);
    for (var i = 0; i < 4 && _rings(tester, at).isEmpty; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    expect(_rings(tester, at), hasLength(1), reason: 'the button has it');
    expect(_framed(tester, at), isFalse);
    await clear(tester);
  });

  testWidgets("the keyboard's line lies on the edge of a row", (tester) async {
    await show(
      tester,
      HyperListGroup(children: [_row('Studio'), _row('Guide'), _row('Notes')]),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.tab);
    final row = tester.getRect(find.widgetWithText(HyperListTile, 'Guide'));
    final line = await _at(tester, row.centerLeft + const Offset(1, 0));
    expect(near(line, ring, 0.05), isTrue, reason: '$line');
    await clear(tester);
  });

  testWidgets("the keyboard's line at a phone's foot has the pill's shape", (
    tester,
  ) async {
    await show(
      tester,
      Center(
        child: HyperNavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
            HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
          ],
        ),
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final bar = tester.getRect(
      find
          .descendant(
            of: find.byType(HyperNavigationBar),
            matching: find.byType(HyperSurface),
          )
          .first,
    );
    // The pill begins 2.7 from the bar's edge.
    final line = await _at(tester, bar.centerLeft + const Offset(4, 0));
    expect(near(line, ring, 0.05), isTrue, reason: '$line');
    await clear(tester);
  });

  testWidgets('the first command stands clear of the field', (tester) async {
    await show(
      tester,
      HyperCommandPalette(
        commands: [
          for (final words in ['Open studio', 'Field guide'])
            HyperCommand(label: words, onPressed: _nothing),
        ],
      ),
    );
    final field = tester.getRect(find.byType(HyperTextField));
    final row = tester.getRect(
      find.widgetWithText(HyperMenuRow, 'Open studio'),
    );
    expect(row.top - field.bottom, moreOrLessEquals(8, epsilon: 0.5));
    await clear(tester);
  });

  testWidgets('a menu of actions has one row under the pointer and the keys', (
    tester,
  ) async {
    const rows = ['Rename', 'Duplicate', 'Archive'];
    await show(
      tester,
      HyperMenu(
        entries: [
          for (final words in rows)
            HyperMenuEntry(label: words, onPressed: _nothing),
        ],
        builder: (context, anchor) =>
            HyperButton(onPressed: anchor.toggle, child: const Text('More')),
      ),
    );
    List<String> marked() => [
      for (final words in rows)
        if (tester
            .widget<HyperMenuRow>(find.widgetWithText(HyperMenuRow, words))
            .states
            .any(const {WidgetState.hovered, WidgetState.focused}.contains))
          words,
    ];
    final mouse = await _over(tester, tester.getCenter(find.text('More')));
    await mouse.down(tester.getCenter(find.text('More')));
    await mouse.up();
    await wait(tester);
    await mouse.moveTo(tester.getCenter(find.text('Rename')));
    await wait(tester);
    expect(marked(), ['Rename']);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(marked(), ['Duplicate']);
    await mouse.moveTo(tester.getCenter(find.text('Archive')));
    await wait(tester);
    expect(marked(), ['Archive']);
    await mouse.removePointer();
    await clear(tester);
  });

  testWidgets('what opens from a date goes on to its edge in a low window', (
    tester,
  ) async {
    await show(
      tester,
      size: const Size(1440, 420),
      width: 360,
      HyperDateTimePicker(
        value: DateTime(2026, 11, 20, 9, 30),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.byType(HyperDateTimePicker));
    await wait(tester);
    final panel = find.byType(HyperFloating);
    final body = find.descendant(
      of: panel,
      matching: find.byType(SingleChildScrollView),
    );
    expect(tester.getRect(body.first), tester.getRect(panel));
    await clear(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the wheels of a time are as wide as its field at a desk', (
    tester,
  ) async {
    for (final (field, panel) in [
      (300.0, 340.0),
      (400.0, 400.0),
      (700.0, 340.0),
    ]) {
      await show(
        tester,
        size: _desk,
        width: field,
        HyperTimeField(
          value: const HyperTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      );
      final clock = tester.getCenter(find.byType(HyperIcon).last);
      final mouse = await _over(tester, clock);
      await mouse.down(clock);
      await mouse.up();
      await wait(tester);
      expect(
        tester.getSize(find.byType(HyperFloating)).width,
        moreOrLessEquals(panel, epsilon: 0.5),
        reason: '$field',
      );
      await mouse.removePointer();
    }
    await clear(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("the line round a code block's button is whole", (tester) async {
    await show(tester, HyperCodeBlock('flutter pub get', label: 'Terminal'));
    await _key(tester, LogicalKeyboardKey.tab);
    final block = find.byType(HyperCodeBlock);
    final ring = _rings(tester, block).single.inflate(5);
    final card = tester.getRect(block);
    expect(ring.top, greaterThanOrEqualTo(card.top));
    expect(ring.right, lessThan(card.right));
    await clear(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('words on a round button that is on are read on its face', (
    tester,
  ) async {
    Color? ink(WidgetTester tester) =>
        tester.renderObject<RenderParagraph>(find.text('B')).text.style?.color;
    for (final theme in [HyperThemeData.light(), HyperThemeData.dark()]) {
      await show(
        tester,
        theme: theme,
        const HyperIconButton.plain(
          icon: Text('B'),
          semanticLabel: 'Bold',
          isSelected: true,
          onPressed: _nothing,
        ),
      );
      expect(ink(tester), theme.colors.onAccent);
    }
    await clear(tester);
  });

  testWidgets("the keyboard's line stays on a bar of tools", (tester) async {
    await show(
      tester,
      const HyperToolbar(
        semanticLabel: 'Marks',
        children: [
          HyperIconButton.plain(
            icon: Text('B'),
            semanticLabel: 'Bold',
            onPressed: _nothing,
          ),
          HyperButton.text(onPressed: _nothing, child: Text('Clear')),
        ],
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    for (final key in [null, LogicalKeyboardKey.arrowRight]) {
      if (key != null) await _key(tester, key);
      final lit = tester
          .widgetList<HyperSurface>(find.byType(HyperSurface))
          .singleWhere((surface) => surface.face.line > 0);
      expect(lit.face.lineGap, lessThanOrEqualTo(-2.5));
      expect(lit.face.radius, 100, reason: "the bar's own round ends");
    }
    await clear(tester);
  });

  testWidgets("the first step's words stand in the middle of its face", (
    tester,
  ) async {
    await show(
      tester,
      const HyperBreadcrumb(
        crumbs: [
          HyperCrumb(label: 'Studio', onPressed: _nothing),
          HyperCrumb(label: 'Guide'),
        ],
      ),
    );
    final words = tester.getRect(find.text('Studio'));
    final mouse = await _over(tester, words.center);
    final picture = await seen(tester);
    final page = colorAt(tester, picture, const Offset(390, 800));
    for (final side in [words.left - 3, words.right + 2.5]) {
      final face = colorAt(tester, picture, Offset(side, words.center.dy));
      expect(near(face, page, 0.011), isFalse, reason: '$side');
    }
    await mouse.removePointer();
    await clear(tester);
  });

  testWidgets("the keyboard's line stands clear of a ring of slices", (
    tester,
  ) async {
    await show(
      tester,
      const Padding(
        padding: EdgeInsets.all(20),
        child: HyperDonutChart(
          semanticLabel: 'Hours',
          legend: false,
          slices: [
            HyperPieSlice(label: 'Studio', value: 3),
            HyperPieSlice(label: 'Guide', value: 2),
          ],
        ),
      ),
    );
    await _key(tester, LogicalKeyboardKey.tab);
    final chart = tester.getRect(find.byType(HyperDonutChart));
    final line = await _at(tester, chart.centerLeft - const Offset(4, 0));
    expect(near(line, ring, 0.05), isTrue, reason: '$line');
    await clear(tester);
  });

  testWidgets("the line of focus round a board's first card is whole", (
    tester,
  ) async {
    await show(
      tester,
      width: 600,
      SizedBox(
        height: 400,
        child: HyperBoard<String>(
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
      tester
              .getRect(
                find
                    .ancestor(
                      of: find.text('Book a room'),
                      matching: find.byType(HyperSurface),
                    )
                    .first,
              )
              .top -
          tester.getRect(list).top,
      greaterThanOrEqualTo(4.5),
    );
    await clear(tester);
  });

  testWidgets('on a black page what is under a pointer is seen', (
    tester,
  ) async {
    final theme = HyperThemeData.dark();
    await show(
      tester,
      theme: theme,
      HyperPagination(page: 0, pageCount: 3, onChanged: (_) {}),
    );
    final step = tester.getCenter(find.byType(HyperIcon).last);
    Future<double> under(Offset at, Offset beside) async {
      final mouse = await _over(tester, at);
      final color = await _at(tester, beside);
      await mouse.removePointer();
      return color.r;
    }

    final number = await under(
      tester.getCenter(find.text('2')),
      _beside(tester, '2'),
    );
    expect(
      number,
      closeTo(await under(step, step - const Offset(12, 0)), 0.005),
    );
    expect(number, greaterThan(0.05));
    await clear(tester);
  });

  testWidgets("the keyboard's line round a page's number stays inside it", (
    tester,
  ) async {
    await show(
      tester,
      HyperPagination(page: 1, pageCount: 3, onChanged: (_) {}),
    );
    final before = await seen(tester);
    for (var i = 0; i < 3; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    final number = _rings(tester, find.byType(HyperPagination)).single;
    final after = await seen(tester);
    final beside = number.inflate(8);
    expect(changed(tester, before, after, number), greaterThan(40));
    for (final strip in [
      Rect.fromLTRB(beside.left, beside.top, number.left, beside.bottom),
      Rect.fromLTRB(number.right, beside.top, beside.right, beside.bottom),
    ]) {
      expect(changed(tester, before, after, strip, least: 60), 0);
    }
    await clear(tester);
  });

  testWidgets('a chosen word of a group keeps its ground until it is pressed', (
    tester,
  ) async {
    for (final theme in [HyperThemeData.light(), HyperThemeData.dark()]) {
      await show(
        tester,
        theme: theme,
        HyperToggleGroup(
          options: const [
            HyperSegment(value: 0, label: 'List'),
            HyperSegment(value: 1, label: 'Grid'),
          ],
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
      );
      final place = _beside(tester, 'List');
      final rest = await _at(tester, place);
      final mouse = await _over(tester, tester.getCenter(find.text('List')));
      expect(await _at(tester, place), rest);
      await mouse.down(tester.getCenter(find.text('List')));
      await wait(tester);
      expect(await _at(tester, place), isNot(rest));
      await mouse.cancel();
      await mouse.removePointer();
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_rings(tester, find.byType(HyperToggleGroup<int>)), hasLength(1));
      expect(await _at(tester, place), rest);
    }
    await clear(tester);
  });

  test("the keyboard's line round a nearly square corner is nearly square", () {
    HyperOutline round(double radius) =>
        HyperOutline(const Rect.fromLTWH(0, 0, 80, 40), radius).deflate(-3.75);
    expect(round(0).radius, 0);
    expect(round(1).radius, lessThan(3.5));
    expect(round(12).radius, 15.75);
  });
}
