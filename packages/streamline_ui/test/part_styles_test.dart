// Every part takes a style of its own, its kind's on the theme says the same,
// and what the app puts in a part keeps the app's theme.
import 'dart:typed_data';

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:streamline_ui/src/material/part.dart';

const _shot = ValueKey('shot');

Widget _app(StreamlineThemeData theme, Widget child) => StreamlineApp(
  theme: theme,
  darkTheme: theme,
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: 420, child: Center(child: child)),
      ),
    ),
  ),
);

Future<Uint8List> _picture(
  WidgetTester tester,
  StreamlineThemeData theme,
  Widget child,
) async {
  await tester.pumpWidget(_app(theme, child));
  await tester.pump(const Duration(seconds: 1));
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  return (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: 2);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

void _nothing() {}
void _any(Object? _) {}

typedef _Part = (
  Widget Function(StreamlineStyle? style),
  StreamlineThemeData Function(StreamlineThemeData theme, StreamlineStyle s),
);

const _options = [
  StreamlineToggleOption(value: 1, label: 'Day'),
  StreamlineToggleOption(value: 2, label: 'Week'),
];

final _day = DateTime(2026, 12, 24);

/// A part of each kind, and the theme with a style for that kind.
final _parts = <String, _Part>{
  'checkbox': (
    (s) => StreamlineCheckbox(
      style: s,
      value: true,
      onChanged: _any,
      label: const Text('Send a copy'),
    ),
    (t, s) => t.copyWith(checkboxStyle: s),
  ),
  'radio': (
    (s) => StreamlineRadio<int>(
      style: s,
      value: 1,
      groupValue: 1,
      onChanged: _any,
      label: const Text('Every day'),
    ),
    (t, s) => t.copyWith(radioStyle: s),
  ),
  'switch': (
    (s) => StreamlineSwitch(
      style: s,
      value: true,
      onChanged: _any,
      label: const Text('Sounds'),
    ),
    (t, s) => t.copyWith(switchStyle: s),
  ),
  'slider': (
    (s) => StreamlineSlider(style: s, value: 0.4, onChanged: _any),
    (t, s) => t.copyWith(sliderStyle: s),
  ),
  'chip': (
    (s) => StreamlineChip(
      style: s,
      label: 'Unread',
      selected: true,
      onSelected: _any,
    ),
    (t, s) => t.copyWith(chipStyle: s),
  ),
  'segmented button': (
    (s) => StreamlineSegmentedButton<int>(
      style: s,
      options: _options,
      value: 1,
      onChanged: _any,
    ),
    (t, s) => t.copyWith(segmentedStyle: s),
  ),
  'toggle group': (
    (s) => StreamlineToggleGroup<int>(
      style: s,
      options: _options,
      selected: const {2},
      onSelectionChanged: _any,
    ),
    (t, s) => t.copyWith(toggleGroupStyle: s),
  ),
  'tab bar': (
    (s) => StreamlineTabBar(
      style: s,
      tabs: const [
        StreamlineTab(label: 'Notes'),
        StreamlineTab(label: 'Files'),
      ],
      selectedIndex: 0,
      onChanged: _any,
    ),
    (t, s) => t.copyWith(tabsStyle: s),
  ),
  'text field': (
    (s) =>
        StreamlineTextField(style: s, label: 'Name', hintText: 'Ada Lovelace'),
    (t, s) => t.copyWith(textFieldStyle: s),
  ),
  'select': (
    (s) => StreamlineSelect<int>(
      style: s,
      items: const [StreamlineSelectItem(value: 1, label: 'Weekly')],
      value: 1,
      onChanged: _any,
      label: 'Report',
    ),
    (t, s) => t.copyWith(selectStyle: s),
  ),
  'number field': (
    (s) => StreamlineNumberField(
      style: s,
      value: 3,
      onChanged: _any,
      label: 'Guests',
    ),
    (t, s) => t.copyWith(numberFieldStyle: s),
  ),
  'date picker': (
    (s) => StreamlineDatePicker(
      style: s,
      value: _day,
      onChanged: _any,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    ),
    (t, s) => t.copyWith(datePickerStyle: s),
  ),
  'card': (
    (s) => StreamlineCard(style: s, child: const Text('Today')),
    (t, s) => t.copyWith(cardStyle: s),
  ),
  'list group': (
    (s) => StreamlineListGroup(
      style: s,
      children: const [
        StreamlineListTile(title: Text('Wi-Fi'), trailing: Text('On')),
        StreamlineListTile(title: Text('Sounds')),
      ],
    ),
    (t, s) => t.copyWith(listGroupStyle: s),
  ),
  'list row': (
    (s) => StreamlineListTile(
      style: s,
      title: const Text('Wi-Fi'),
      selected: true,
      onTap: _nothing,
    ),
    (t, s) => t.copyWith(listRowStyle: s),
  ),
  'disclosure': (
    (s) => StreamlineDisclosure(
      style: s,
      initiallyExpanded: true,
      title: const Text('Delivery'),
      child: const Text('In two days.'),
    ),
    (t, s) => t.copyWith(disclosureStyle: s),
  ),
  'dialog': (
    (s) => StreamlineDialog(
      style: s,
      title: const Text('Delete it?'),
      content: const Text('This cannot be undone.'),
    ),
    (t, s) => t.copyWith(dialogStyle: s),
  ),
  'banner': (
    (s) => StreamlineBanner(style: s, message: const Text('Saved')),
    (t, s) => t.copyWith(bannerStyle: s),
  ),
  'badge': (
    (s) => StreamlineBadge(style: s, label: '12'),
    (t, s) => t.copyWith(badgeStyle: s),
  ),
  'progress bar': (
    (s) => StreamlineProgressBar(style: s, value: 0.5),
    (t, s) => t.copyWith(progressStyle: s),
  ),
  'menu': (
    (s) => StreamlineMenuSurface(
      style: s,
      child: const StreamlineMenuItem(label: 'Copy', states: {}),
    ),
    (t, s) => t.copyWith(menuStyle: s),
  ),
  'floating button': (
    (s) => StreamlineFloatingActionButton(
      style: s,
      onPressed: _nothing,
      semanticLabel: 'New',
      icon: const StreamlineIcon(StreamlineIcons.plus),
      label: const Text('New'),
    ),
    (t, s) => t.copyWith(fabStyle: s),
  ),
  'pagination': (
    (s) => StreamlinePagination(style: s, page: 1, count: 4, onChanged: _any),
    (t, s) => t.copyWith(paginationStyle: s),
  ),
};

void main() {
  final theme = StreamlineThemeData.dark();
  final own = const StreamlineStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFFFFD9A0)),
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(3))),
  ).merge(StreamlineFinish.satin.asStyle());

  for (final MapEntry(key: name, value: (build, kind)) in _parts.entries) {
    testWidgets("$name: its own style and its kind's agree", (tester) async {
      final asItIs = await _picture(tester, theme, build(null));
      final styled = await _picture(tester, theme, build(own));
      expect(styled, isNot(equals(asItIs)));
      expect(
        await _picture(tester, kind(theme, own), build(null)),
        equals(styled),
      );
    });
  }

  testWidgets('a jewel lights in the colour the style gives', (tester) async {
    // By day its glass is red whatever the accent is.
    final day = StreamlineThemeData.light();
    const teal = StreamlineStyle(
      backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
    );
    for (final name in ['checkbox', 'radio', 'switch', 'slider', 'chip']) {
      final build = _parts[name]!.$1;
      expect(
        await _picture(tester, day, build(teal)),
        isNot(equals(await _picture(tester, day, build(null)))),
        reason: name,
      );
    }
  });

  testWidgets('what stands in a card keeps the theme of the app', (
    tester,
  ) async {
    late StreamlineThemeData inside;
    await tester.pumpWidget(
      _app(
        theme,
        StreamlineCard(
          style: own.merge(StreamlineFinish.satin.asStyle()),
          child: Builder(
            builder: (context) {
              inside = StreamlineTheme.of(context);
              return const Text('Today');
            },
          ),
        ),
      ),
    );
    expect(inside, theme);
    final words = tester.widget<RichText>(
      find.descendant(of: find.text('Today'), matching: find.byType(RichText)),
    );
    expect(words.text.style!.color, const Color(0xFFFFD9A0));
  });

  testWidgets("a field's name keeps the ink of the page", (tester) async {
    await tester.pumpWidget(_app(theme, _parts['text field']!.$1(own)));
    final name = tester.widget<RichText>(
      find.descendant(of: find.text('NAME'), matching: find.byType(RichText)),
    );
    expect(name.text.style!.color, theme.colors.inkSoft);
  });

  testWidgets('a style given later keeps the focus and the words', (
    tester,
  ) async {
    final build = _parts['text field']!.$1;
    await tester.pumpWidget(_app(theme, build(null)));
    await tester.enterText(find.byType(EditableText), 'Grace');
    await tester.pumpWidget(_app(theme, build(own)));
    await tester.pump(const Duration(seconds: 1));
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    expect(field.textEditingValue.text, 'Grace');
    expect(field.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets("a popover's key is not dressed with its plate", (tester) async {
    late StreamlineThemeData key;
    late StreamlineThemeData content;
    await tester.pumpWidget(
      _app(
        theme,
        StreamlinePopover(
          style: own,
          builder: (context, anchor) {
            key = StreamlineTheme.of(context);
            return StreamlineButton(
              onPressed: anchor.toggle,
              child: const Text('Filters'),
            );
          },
          content: (context, close) {
            content = StreamlineTheme.of(context);
            return const Text('Only open tasks');
          },
        ),
      ),
    );
    await tester.tap(find.text('FILTERS'));
    await tester.pumpAndSettle();
    expect(find.text('Only open tasks'), findsOneWidget);
    expect(key, theme);
    expect(content, theme);
  });

  testWidgets('compact takes 8 from rows and fields', (tester) async {
    Future<double> tall(String name, StreamlineDensity density) async {
      await tester.pumpWidget(
        _app(theme.copyWith(density: density), _parts[name]!.$1(null)),
      );
      await tester.pump(const Duration(seconds: 1));
      return tester.getSize(find.byType(MetalPart).first).height;
    }

    for (final name in ['text field', 'select', 'number field', 'tab bar']) {
      expect(
        await tall(name, StreamlineDensity.standard) -
            await tall(name, StreamlineDensity.compact),
        8,
        reason: name,
      );
    }
  });

  testWidgets("a link takes its kind's cursor", (tester) async {
    const style = StreamlineStyle(
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
    );
    await tester.pumpWidget(
      _app(
        theme.copyWith(linkStyle: style),
        StreamlineLink(onPressed: () {}, child: const Text('Terms')),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Terms')));
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  testWidgets('words read on a plate or a pane of its own', (tester) async {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
    }

    final faint = <String>{};
    for (final (theme, plate) in [
      (StreamlineThemeData.light(), const Color(0xFF14393A)),
      (StreamlineThemeData.dark(), const Color(0xFFF6EFDC)),
    ]) {
      final style = StreamlineStyle(
        backgroundColor: WidgetStatePropertyAll(plate),
      );
      for (final name in [
        'card',
        'list group',
        'dialog',
        'banner',
        'menu',
        'disclosure',
        'text field',
        'select',
        'number field',
      ]) {
        await tester.pumpWidget(_app(theme, _parts[name]!.$1(style)));
        await tester.pump(const Duration(seconds: 1));
        for (final words in tester.widgetList<RichText>(
          find.descendant(
            of: find.byKey(_shot),
            matching: find.byType(RichText),
          ),
        )) {
          final text = words.text.toPlainText();
          // A field's name stands on the page.
          if (const {'NAME', 'REPORT', 'GUESTS'}.contains(text.toUpperCase())) {
            continue;
          }
          final color = Color.alphaBlend(words.text.style!.color!, plate);
          // The theme's own ink is the page's, and sinks into this plate.
          if (contrast(color, plate) <= contrast(theme.colors.ink, plate)) {
            faint.add('$name: $text');
          }
        }
      }
    }
    expect(faint, isEmpty);
  });

  final table = StreamlineDataTableController<String>(
    rows: const ['Porto', 'Faro'],
    columns: [
      StreamlineDataColumn(id: 'to', label: 'To', sortKey: (r) => r),
      const StreamlineDataColumn(id: 'note', label: 'Note'),
    ],
  );
  tearDownAll(table.dispose);
  final keyed = <String, Widget Function(StreamlineStyle?)>{
    for (final name in ['select', 'number field', 'date picker'])
      name: _parts[name]!.$1,
    'combobox': (s) => StreamlineCombobox<String>(
      style: s,
      label: 'To',
      options: const ['Porto', 'Faro'],
      value: 'Faro',
      displayStringForOption: (o) => o,
      onSelected: _any,
    ),
    'password field': (s) => StreamlinePasswordField(style: s, label: 'Code'),
    'calendar': (s) => StreamlineCalendar(
      style: s,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: _day,
      selectedDate: _day,
      onDateChanged: _any,
    ),
    'data table': (s) => StreamlineDataTable<String>(
      style: s,
      controller: table,
      cellBuilder: (context, row, column) => Text(row),
    ),
  };
  for (final MapEntry(key: name, value: build) in keyed.entries) {
    testWidgets('$name: its light reaches the keys in it', (tester) async {
      for (final (light, effects) in [
        (
          StreamlineFinish.satin.asStyle(),
          theme.effects.copyWith(finish: StreamlineFinish.satin),
        ),
        (StreamlineEffects.plain.asStyle(), StreamlineEffects.plain),
      ]) {
        final own = await _picture(tester, theme, build(light));
        final app = theme.copyWith(effects: effects);
        expect(own, isNot(equals(await _picture(tester, theme, build(null)))));
        expect(own, equals(await _picture(tester, app, build(null))));
      }
    });
  }
}
