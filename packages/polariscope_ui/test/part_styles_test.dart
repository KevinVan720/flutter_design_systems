// Every part takes a style of its own, its kind's on the theme says the same,
// and what the app puts in a part keeps the app's theme.
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';

const _shot = ValueKey('shot');

Widget _app(PolariscopeThemeData theme, Widget child) => PolariscopeApp(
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
  PolariscopeThemeData theme,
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
  Widget Function(PolariscopeStyle? style),
  PolariscopeThemeData Function(PolariscopeThemeData theme, PolariscopeStyle s),
);

const _options = [
  PolariscopeToggleOption(value: 1, label: 'Day'),
  PolariscopeToggleOption(value: 2, label: 'Week'),
];

final _day = DateTime(2026, 12, 24);

const _hours = [
  PolariscopeChartSeries(
    label: 'Hours',
    points: [PolariscopeChartPoint(0, 2), PolariscopeChartPoint(1, 5)],
  ),
];

/// A part of each kind, and the theme with a style for that kind.
final _parts = <String, _Part>{
  'checkbox': (
    (s) => PolariscopeCheckbox(
      style: s,
      value: true,
      onChanged: _any,
      label: const Text('Send a copy'),
    ),
    (t, s) => t.copyWith(checkboxStyle: s),
  ),
  'radio': (
    (s) => PolariscopeRadio<int>(
      style: s,
      value: 1,
      groupValue: 1,
      onChanged: _any,
      label: const Text('Every day'),
    ),
    (t, s) => t.copyWith(radioStyle: s),
  ),
  'switch': (
    (s) => PolariscopeSwitch(
      style: s,
      value: true,
      onChanged: _any,
      label: const Text('Sounds'),
    ),
    (t, s) => t.copyWith(switchStyle: s),
  ),
  'slider': (
    (s) => PolariscopeSlider(style: s, value: 0.4, onChanged: _any),
    (t, s) => t.copyWith(sliderStyle: s),
  ),
  'chip': (
    (s) => PolariscopeChip(
      style: s,
      label: 'Unread',
      selected: true,
      onSelected: _any,
    ),
    (t, s) => t.copyWith(chipStyle: s),
  ),
  'segmented button': (
    (s) => PolariscopeSegmentedButton<int>(
      style: s,
      options: _options,
      value: 1,
      onChanged: _any,
    ),
    (t, s) => t.copyWith(segmentedStyle: s),
  ),
  'toggle group': (
    (s) => PolariscopeToggleGroup<int>(
      style: s,
      options: _options,
      selected: const {2},
      onSelectionChanged: _any,
    ),
    (t, s) => t.copyWith(toggleGroupStyle: s),
  ),
  'tab bar': (
    (s) => PolariscopeTabBar(
      style: s,
      tabs: const [
        PolariscopeTab(label: 'Notes'),
        PolariscopeTab(label: 'Files'),
      ],
      selectedIndex: 0,
      onChanged: _any,
    ),
    (t, s) => t.copyWith(tabsStyle: s),
  ),
  'text field': (
    (s) =>
        PolariscopeTextField(style: s, label: 'Name', hintText: 'Ada Lovelace'),
    (t, s) => t.copyWith(textFieldStyle: s),
  ),
  'select': (
    (s) => PolariscopeSelect<int>(
      style: s,
      items: const [PolariscopeSelectItem(value: 1, label: 'Weekly')],
      value: 1,
      onChanged: _any,
      label: 'Report',
    ),
    (t, s) => t.copyWith(selectStyle: s),
  ),
  'number field': (
    (s) => PolariscopeNumberField(
      style: s,
      value: 3,
      onChanged: _any,
      label: 'Guests',
    ),
    (t, s) => t.copyWith(numberFieldStyle: s),
  ),
  'date picker': (
    (s) => PolariscopeDatePicker(
      style: s,
      value: _day,
      onChanged: _any,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    ),
    (t, s) => t.copyWith(datePickerStyle: s),
  ),
  'card': (
    (s) => PolariscopeCard(style: s, child: const Text('Today')),
    (t, s) => t.copyWith(cardStyle: s),
  ),
  'list group': (
    (s) => PolariscopeListGroup(
      style: s,
      children: const [
        PolariscopeListTile(title: Text('Wi-Fi'), trailing: Text('On')),
        PolariscopeListTile(title: Text('Sounds')),
      ],
    ),
    (t, s) => t.copyWith(listGroupStyle: s),
  ),
  'list row': (
    (s) => PolariscopeListTile(
      style: s,
      title: const Text('Wi-Fi'),
      selected: true,
      onTap: _nothing,
    ),
    (t, s) => t.copyWith(listRowStyle: s),
  ),
  'disclosure': (
    (s) => PolariscopeDisclosure(
      style: s,
      initiallyExpanded: true,
      title: const Text('Delivery'),
      child: const Text('In two days.'),
    ),
    (t, s) => t.copyWith(disclosureStyle: s),
  ),
  'dialog': (
    (s) => PolariscopeDialog(
      style: s,
      title: const Text('Delete it?'),
      content: const Text('This cannot be undone.'),
    ),
    (t, s) => t.copyWith(dialogStyle: s),
  ),
  'banner': (
    (s) => PolariscopeBanner(style: s, message: const Text('Saved')),
    (t, s) => t.copyWith(bannerStyle: s),
  ),
  'badge': (
    (s) => PolariscopeBadge(style: s, label: '12'),
    (t, s) => t.copyWith(badgeStyle: s),
  ),
  'progress bar': (
    (s) => PolariscopeProgressBar(style: s, value: 0.5),
    (t, s) => t.copyWith(progressStyle: s),
  ),
  'menu': (
    (s) => PolariscopeMenuSurface(
      style: s,
      child: const PolariscopeMenuItem(label: 'Copy', states: {}),
    ),
    (t, s) => t.copyWith(menuStyle: s),
  ),
  'floating button': (
    (s) => PolariscopeFloatingActionButton(
      style: s,
      onPressed: _nothing,
      semanticLabel: 'New',
      icon: const PolariscopeIcon(PolariscopeIcons.plus),
      label: const Text('New'),
    ),
    (t, s) => t.copyWith(fabStyle: s),
  ),
  'line chart': (
    (s) => PolariscopeLineChart(
      style: s,
      semanticLabel: 'Hours',
      categories: const ['Mon', 'Tue'],
      series: _hours,
    ),
    (t, s) => t.copyWith(chartStyle: s),
  ),
  'area chart': (
    (s) => PolariscopeAreaChart(
      style: s,
      semanticLabel: 'Hours',
      categories: const ['Mon', 'Tue'],
      series: _hours,
    ),
    (t, s) => t.copyWith(chartStyle: s),
  ),
  'bar chart': (
    (s) => PolariscopeBarChart(
      style: s,
      semanticLabel: 'Hours',
      categories: const ['Mon', 'Tue'],
      series: _hours,
    ),
    (t, s) => t.copyWith(chartStyle: s),
  ),
  'pagination': (
    (s) => PolariscopePagination(style: s, page: 1, count: 4, onChanged: _any),
    (t, s) => t.copyWith(paginationStyle: s),
  ),
};

void main() {
  final theme = PolariscopeThemeData.night();
  const own = PolariscopeStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFFFFD9A0)),
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(3))),
  );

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

  testWidgets('what stands in a card keeps the theme of the app', (
    tester,
  ) async {
    late PolariscopeThemeData inside;
    await tester.pumpWidget(
      _app(
        theme,
        PolariscopeCard(
          style: own.merge(PolariscopeBands.none.asStyle()),
          child: Builder(
            builder: (context) {
              inside = PolariscopeTheme.of(context);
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
      find.descendant(of: find.text('Name'), matching: find.byType(RichText)),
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
    late PolariscopeThemeData key;
    late PolariscopeThemeData content;
    await tester.pumpWidget(
      _app(
        theme,
        PolariscopePopover(
          style: own,
          builder: (context, anchor) {
            key = PolariscopeTheme.of(context);
            return PolariscopeButton(
              onPressed: anchor.toggle,
              child: const Text('Filters'),
            );
          },
          content: (context, close) {
            content = PolariscopeTheme.of(context);
            return const Text('Only open tasks');
          },
        ),
      ),
    );
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Only open tasks'), findsOneWidget);
    expect(key, theme);
    expect(content, theme);
  });

  testWidgets('compact takes 8 from rows and fields', (tester) async {
    Future<double> tall(String name, PolariscopeDensity density) async {
      await tester.pumpWidget(
        _app(theme.copyWith(density: density), _parts[name]!.$1(null)),
      );
      await tester.pump(const Duration(seconds: 1));
      return tester.getSize(find.byType(Moulding).first).height;
    }

    for (final name in ['text field', 'select', 'number field', 'tab bar']) {
      expect(
        await tall(name, PolariscopeDensity.standard) -
            await tall(name, PolariscopeDensity.compact),
        8,
        reason: name,
      );
    }
  });

  testWidgets("a link takes its kind's cursor", (tester) async {
    const style = PolariscopeStyle(
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
    );
    await tester.pumpWidget(
      _app(
        theme.copyWith(linkStyle: style),
        PolariscopeLink(onPressed: () {}, child: const Text('Terms')),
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
      (PolariscopeThemeData.day(), const Color(0xFF14393A)),
      (PolariscopeThemeData.night(), const Color(0xFFF6EFDC)),
    ]) {
      final style = PolariscopeStyle(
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
}
