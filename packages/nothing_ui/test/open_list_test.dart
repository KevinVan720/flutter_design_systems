// The lists that a field, a button or a sign in a text opens: what marks a row,
// and where they stand.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/popover.dart';
import 'package:nothing_ui/src/parts/select.dart';

import 'support.dart';

const _cities = ['Lima', 'Lisbon', 'Oslo'];

// The rows with a ground of their own, and those with the ring of focus.
({List<String> grey, List<String> ringed}) _marked(
  WidgetTester tester,
  List<String> rows,
) {
  final grey = <String>[], ringed = <String>[];
  for (final words in rows) {
    final row = find.ancestor(
      of: find.text(words),
      matching: find.byType(NothingMenuRow),
    );
    final face = tester
        .widget<NothingSurface>(
          find.descendant(of: row, matching: find.byType(NothingSurface)),
        )
        .face;
    if (face.fill.a > 0.01) grey.add(words);
    if (face.focus > 0) ringed.add(words);
  }
  return (grey: grey, ringed: ringed);
}

Future<TestGesture> _pointer(WidgetTester tester) async {
  final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await pointer.addPointer(location: Offset.zero);
  addTearDown(pointer.removePointer);
  return pointer;
}

final Map<String, (Finder, Widget Function())> _lists = {
  'select': (
    find.byType(NothingSelect<String>),
    () => NothingSelect<String>(
      items: [
        for (final city in _cities) NothingSelectItem(value: city, label: city),
      ],
      value: null,
      onChanged: (_) {},
    ),
  ),
  'combobox': (
    find.byType(NothingCombobox<String>),
    () => NothingCombobox<String>(options: _cities, onSelected: (_) {}),
  ),
  'tag input': (
    find.byType(NothingTagInput<String>),
    () => NothingTagInput<String>(
      values: const [],
      options: _cities,
      onChanged: (_) {},
    ),
  ),
  'menu': (
    find.text('Open'),
    () => NothingMenu(
      entries: [
        for (final city in _cities)
          NothingMenuEntry(label: city, onPressed: () {}),
      ],
      builder: (context, anchor) =>
          NothingButton(onPressed: anchor.toggle, child: const Text('Open')),
    ),
  ),
  'command palette': (
    find.text('Lima'),
    () => NothingCommandPalette(
      onSelected: (_) {},
      commands: [
        for (final city in _cities)
          NothingCommand(label: city, onPressed: () {}),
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
      expect(_marked(tester, _cities).grey, ['Oslo']);
      expect(_marked(tester, _cities).ringed, ['Oslo']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_marked(tester, _cities).grey, ['Lima']);
      expect(_marked(tester, _cities).ringed, ['Lima']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('the chosen row has a tick and no more, the same in a select and '
      'in a combobox', (tester) async {
    final seen = <(double, double, double, Color)>[];
    for (final field in [
      NothingSelect<String>(
        items: [
          for (final city in _cities)
            NothingSelectItem(value: city, label: city),
        ],
        value: 'Lisbon',
        onChanged: (_) {},
      ),
      NothingCombobox<String>(
        options: _cities,
        value: 'Lisbon',
        onSelected: (_) {},
      ),
    ]) {
      await show(tester, field);
      await tester.tap(find.text('Lisbon'));
      await tester.pumpAndSettle();
      expect(_marked(tester, ['Lima', 'Oslo']).grey, isEmpty);
      final panel = find.byType(NothingMenuPanel);
      final words = find.descendant(of: panel, matching: find.text('Lisbon'));
      final row = find.ancestor(
        of: words,
        matching: find.byType(NothingMenuRow),
      );
      final face = tester
          .widget<NothingSurface>(
            find.descendant(of: row, matching: find.byType(NothingSurface)),
          )
          .face;
      expect((face.fill.a, face.focus), (0, 0));
      final tick = find.descendant(
        of: panel,
        matching: find.byType(NothingIcon),
      );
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

  testWidgets('with nothing chosen the words stand where the field\'s do', (
    tester,
  ) async {
    await show(
      tester,
      NothingCombobox<String>(
        options: _cities,
        hintText: 'City',
        onSelected: (_) {},
      ),
    );
    final hint = tester.getRect(find.text('City')).left;
    await tester.tap(find.byType(NothingCombobox<String>));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Oslo')).left, closeTo(hint, 8));
  });

  testWidgets(
    'in the dark an open list is lighter than the page, with an edge',
    (tester) async {
      await show(tester, _lists['combobox']!.$2());
      await tester.tap(find.byType(NothingCombobox<String>));
      await tester.pumpAndSettle();
      final face = tester
          .widget<NothingSurface>(
            find
                .descendant(
                  of: find.byType(NothingMenuPanel),
                  matching: find.byType(NothingSurface),
                )
                .first,
          )
          .face;
      final page = NothingColors.dark.page;
      expect(
        face.fill.computeLuminance(),
        greaterThan(page.computeLuminance() + 0.01),
      );
      expect(
        face.line!.computeLuminance(),
        greaterThan(face.fill.computeLuminance()),
      );
    },
  );

  // At the foot of the window they open upwards.
  for (final (name, build) in <(String, Widget Function())>[
    (
      'select',
      () => NothingSelect<String>(
        labelText: 'City',
        items: [
          for (final city in _cities)
            NothingSelectItem(value: city, label: city),
        ],
        value: 'Oslo',
        onChanged: (_) {},
      ),
    ),
    (
      'combobox',
      () => NothingCombobox<String>(
        labelText: 'City',
        options: _cities,
        value: 'Oslo',
        onSelected: (_) {},
      ),
    ),
    (
      'tag input',
      () => NothingTagInput<String>(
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
        NothingApp(
          debugShowCheckedModeBanner: false,
          home: Align(alignment: Alignment.bottomCenter, child: build()),
        ),
      );
      await tester.pumpAndSettle();
      final word = tester.getRect(find.text('City'));
      await tester.tapAt(Offset(200, word.bottom + 30));
      await tester.pumpAndSettle();
      final list = tester.getRect(find.byType(NothingMenuPanel));
      expect(list.bottom, lessThanOrEqualTo(word.top));
      expect(word.top - list.bottom, lessThan(16));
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
      NothingApp(
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            width: 320,
            child: NothingDateField(
              labelText: 'Due',
              value: DateTime(2026, 6, 18),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NothingFieldButton));
    await tester.pumpAndSettle();
    final word = tester.getRect(find.text('Due').first);
    final month = tester.getRect(find.byType(NothingFloating));
    expect(month.bottom, lessThanOrEqualTo(word.top));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
