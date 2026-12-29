// The lists that a field, a button or a sign in a text opens: what marks a row,
// and where they stand.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui/src/parts/popover.dart';
import 'package:one_design_ui/src/parts/select.dart';

import 'support.dart';

const _cities = ['Lima', 'Lisbon', 'Oslo'];

final Color _page = OneThemeData.light().colors.page;

Widget _named() => OneSelect<String>(
  labelText: 'City',
  items: [for (final city in _cities) OneSelectItem(value: city, label: city)],
  value: 'Oslo',
  onChanged: (_) {},
);

// The rows with a ground of their own, and those with the ring of focus.
({List<String> grey, List<String> ringed}) _marked(
  WidgetTester tester,
  List<String> rows,
) {
  final grey = <String>[], ringed = <String>[];
  for (final words in rows) {
    final piece = _piece(tester, find.text(words));
    if (piece.washes && piece.states.any(_washed.contains)) grey.add(words);
    if (piece.face.line > 0) ringed.add(words);
  }
  return (grey: grey, ringed: ringed);
}

const _washed = {WidgetState.hovered, WidgetState.pressed};

// The piece of the row with [words].
OneSurface _piece(WidgetTester tester, Finder words) => tester.widget(
  find.descendant(
    of: find.ancestor(of: words, matching: find.byType(OneMenuRow)),
    matching: find.byType(OneSurface),
  ),
);

Future<TestGesture> _pointer(WidgetTester tester) async {
  final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await pointer.addPointer(location: Offset.zero);
  addTearDown(pointer.removePointer);
  return pointer;
}

final Map<String, (Finder, Widget Function())> _lists = {
  'select': (
    find.byType(OneSelect<String>),
    () => OneSelect<String>(
      items: [
        for (final city in _cities) OneSelectItem(value: city, label: city),
      ],
      value: null,
      onChanged: (_) {},
    ),
  ),
  'combobox': (
    find.byType(OneCombobox<String>),
    () => OneCombobox<String>(
      options: _cities,
      displayStringForOption: (city) => city,
      onSelected: (_) {},
    ),
  ),
  'tag input': (
    find.byType(OneTagInput<String>),
    () => OneTagInput<String>(
      values: const [],
      options: _cities,
      onChanged: (_) {},
    ),
  ),
  'menu': (
    find.text('Open'),
    () => OneMenu(
      entries: [
        for (final city in _cities) OneMenuEntry(label: city, onPressed: () {}),
      ],
      builder: (context, anchor) =>
          OneButton(onPressed: anchor.toggle, child: const Text('Open')),
    ),
  ),
  'command palette': (
    find.text('Lima'),
    () => OneCommandPalette(
      onSelected: (_) {},
      commands: [
        for (final city in _cities) OneCommand(label: city, onPressed: () {}),
      ],
    ),
  ),
};

void main() {
  for (final MapEntry(key: name, value: (opener, build)) in _lists.entries) {
    testWidgets('one row of a $name is lit: the pointer\'s or the keys\'', (
      tester,
    ) async {
      await show(tester, build());
      if (name != 'command palette') {
        await tester.tap(opener);
        await tester.pumpAndSettle();
      }
      expect(_marked(tester, _cities).grey.length, lessThanOrEqualTo(1));
      expect(_marked(tester, _cities).ringed, isEmpty);
      final pointer = await _pointer(tester);
      await pointer.moveTo(tester.getCenter(find.text('Lisbon')));
      await tester.pumpAndSettle();
      expect(_marked(tester, _cities).grey, ['Lisbon']);
      expect(_marked(tester, _cities).ringed, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_marked(tester, _cities).grey, isEmpty);
      expect(_marked(tester, _cities).ringed, ['Oslo']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_marked(tester, _cities).grey, isEmpty);
      expect(_marked(tester, _cities).ringed, ['Lima']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('the chosen row has a tick and no more, the same in a select and '
      'in a combobox', (tester) async {
    final seen = <(double, double, double, Color)>[];
    for (final field in [
      OneSelect<String>(
        items: [
          for (final city in _cities) OneSelectItem(value: city, label: city),
        ],
        value: 'Lisbon',
        onChanged: (_) {},
      ),
      OneCombobox<String>(
        options: _cities,
        displayStringForOption: (city) => city,
        value: 'Lisbon',
        onSelected: (_) {},
      ),
    ]) {
      await show(tester, field);
      await tester.tap(find.text('Lisbon'));
      await tester.pumpAndSettle();
      expect(_marked(tester, ['Lima', 'Oslo']).grey, isEmpty);
      final panel = find.byType(OneMenuPanel);
      final words = find.descendant(of: panel, matching: find.text('Lisbon'));
      expect(_piece(tester, words).states.any(_washed.contains), isFalse);
      expect(_piece(tester, words).face.line, 0);
      final tick = find.descendant(of: panel, matching: find.byType(OneIcon));
      expect(tick, findsOneWidget);
      seen.add((
        tester.getRect(tick).left,
        tester.getRect(words).left,
        tester.getRect(panel).left,
        DefaultTextStyle.of(tester.element(words)).style.color!,
      ));
      await tester.pumpWidget(const SizedBox());
    }
    expect(seen.first, seen.last);
  });

  testWidgets(
    'the grey of the first and the last row ends at the round corners '
    'of a list',
    (tester) async {
      final pointer = await _pointer(tester);
      for (final name in ['select', 'combobox', 'menu']) {
        final (opener, build) = _lists[name]!;
        await show(tester, ColoredBox(color: _page, child: build()));
        await tester.tap(opener);
        await tester.pumpAndSettle();
        final panel = tester.getRect(find.byType(OneMenuPanel));
          await pointer.moveTo(tester.getCenter(find.text('Lisbon')));
        await tester.pumpAndSettle();
        final before = await seen(tester);
        await pointer.moveTo(tester.getCenter(find.text('Lima')));
        await tester.pumpAndSettle();
        final after = await seen(tester);
        // Seen in the row, and not in the corner over it.
        expect(
          changed(
            tester,
            before,
            after,
            Rect.fromCircle(
              center: tester.getCenter(find.text('Lima')) + const Offset(60, 0),
              radius: 4,
            ),
            least: 12,
          ),
          greaterThan(30),
          reason: name,
        );
        expect(
          changed(
            tester,
            before,
            after,
            panel.topLeft & const Size(5, 5),
            least: 6,
          ),
          0,
          reason: name,
        );
        await clear(tester);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a press on a select leaves its name as it is', (tester) async {
    final theme = OneThemeData.light();
    await show(tester, theme: theme, _named());
    Color name() => tester
        .renderObject<RenderParagraph>(find.text('City'))
        .text
        .style!
        .color!;
    final rest = name();
    await tester.tap(find.text('Oslo'));
    await tester.pumpAndSettle();
    expect(name(), rest);
  });

  // At the foot of the window they open upwards.
  for (final (name, build) in <(String, Widget Function())>[
    (
      'select',
      () => OneSelect<String>(
        labelText: 'City',
        items: [
          for (final city in _cities) OneSelectItem(value: city, label: city),
        ],
        value: 'Oslo',
        onChanged: (_) {},
      ),
    ),
    (
      'combobox',
      () => OneCombobox<String>(
        labelText: 'City',
        options: _cities,
        displayStringForOption: (city) => city,
        value: 'Oslo',
        onSelected: (_) {},
      ),
    ),
    (
      'tag input',
      () => OneTagInput<String>(
        labelText: 'City',
        values: const [],
        options: _cities,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('the list of a $name over its field leaves its name whole', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        OneApp(
          debugShowCheckedModeBanner: false,
          home: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(alignment: Alignment.bottomCenter, child: build()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final word = tester.getRect(find.text('City'));
      await tester.tapAt(Offset(200, word.bottom + 30));
      await tester.pumpAndSettle();
      final list = tester.getRect(find.byType(OneMenuPanel));
      // Whole, or wholly under the list.
      expect(
        list.bottom <= word.top || list.expandToInclude(word) == list,
        isTrue,
        reason: '$list, $word',
      );
    });
  }

  testWidgets('a calendar over its field leaves its name whole', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(900, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            width: 320,
            child: OneDateField(
              labelText: 'Due',
              value: DateTime(2026, 6, 18),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OneFieldButton));
    await tester.pumpAndSettle();
    final word = tester.getRect(find.text('Due').first);
    final month = tester.getRect(find.byType(OneFloating));
    expect(month.bottom, lessThanOrEqualTo(word.top));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
