// The lists that open from a field, and a field without a line of its own.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/parts/popover.dart';
import 'package:hyper_design_ui/src/parts/select.dart';

import 'support.dart';

const _projects = ['Open studio', 'Field guide', 'Workshop series'];

Finder _row(String label) => find.widgetWithText(HyperMenuRow, label);

HyperSurface _surface(WidgetTester tester, String label) =>
    tester.widget<HyperSurface>(
      find.descendant(of: _row(label), matching: find.byType(HyperSurface)),
    );

// What marks a row: the ring of the keyboard, and the grey under a pointer.
({bool ring, bool grey}) _mark(WidgetTester tester, String label) {
  final surface = _surface(tester, label);
  return (
    ring: surface.face.line > 0,
    grey: surface.states.contains(WidgetState.hovered),
  );
}

const _plain = (ring: false, grey: false);
const _grey = (ring: false, grey: true);

// Presses [at] with a mouse, which stays there.
Future<TestGesture> _press(WidgetTester tester, Finder at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: tester.getCenter(at));
  await mouse.down(tester.getCenter(at));
  await mouse.up();
  return mouse;
}

Widget _select() => HyperSelect<String>(
  labelText: 'Project',
  items: [
    for (final project in _projects)
      HyperSelectItem(value: project, label: project),
  ],
  value: 'Open studio',
  onChanged: (_) {},
);

Widget _combobox() => HyperCombobox<String>(
  labelText: 'Project',
  options: _projects,
  displayStringForOption: (project) => project,
  value: 'Open studio',
  onSelected: (_) {},
);

void main() {
  for (final (name, build, field) in [
    ('select', _select, HyperSelect<String>),
    ('combobox', _combobox, HyperCombobox<String>),
  ]) {
    testWidgets('a $name opened with a press marks its chosen row alone', (
      tester,
    ) async {
      await show(tester, build(), width: 300);
      final mouse = await _press(tester, find.byType(field));
      await wait(tester);
      for (final project in _projects) {
        expect(_mark(tester, project), _plain, reason: project);
      }
      // One mark for what is chosen: the words in the accent, and the tick.
      expect(
        find.descendant(
          of: _row('Open studio'),
          matching: find.byType(HyperIcon),
        ),
        findsOneWidget,
      );
      await mouse.removePointer();
      await clear(tester);
    });

    testWidgets('a $name has one row under the pointer and the keys', (
      tester,
    ) async {
      await show(tester, build(), width: 300);
      final mouse = await _press(tester, find.byType(field));
      await wait(tester);
      await mouse.moveTo(tester.getCenter(_row('Field guide')));
      await wait(tester);
      expect(_mark(tester, 'Open studio'), _plain);
      expect(_mark(tester, 'Field guide'), _grey);
      expect(_mark(tester, 'Workshop series'), _plain);

      // The ring of the keyboard comes with an arrow key.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await wait(tester);
      expect(_mark(tester, 'Field guide'), _plain);
      expect(_mark(tester, 'Workshop series').ring, isTrue);
      await mouse.removePointer();
      await clear(tester);
    });
  }

  testWidgets('the ring comes to tags and commands with an arrow key', (
    tester,
  ) async {
    await show(
      tester,
      width: 300,
      HyperTagInput<String>(
        labelText: 'Projects',
        options: _projects,
        displayStringForOption: (project) => project,
        values: const [],
        onChanged: (_) {},
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    await wait(tester);
    expect(_mark(tester, 'Open studio'), _grey);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await wait(tester);
    expect(_mark(tester, 'Open studio'), _plain);
    expect(_mark(tester, 'Field guide').ring, isTrue);
    await clear(tester);

    await show(
      tester,
      HyperCommandPalette(
        commands: [
          for (final project in _projects)
            HyperCommand(label: project, onPressed: () {}),
        ],
      ),
    );
    expect(_mark(tester, 'Open studio'), _grey);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await wait(tester);
    expect(_mark(tester, 'Open studio'), _plain);
    expect(_mark(tester, 'Field guide').ring, isTrue);
    await clear(tester);
  });

  testWidgets('the words of a list stand under those of its field', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      for (final build in [_select, _combobox]) {
        await show(tester, build(), width: 300, direction: direction);
        await tester.tap(find.text('Open studio'));
        await wait(tester);
        double begins(Rect words) =>
            direction == TextDirection.ltr ? words.left : words.right;
        final row = _row('Open studio');
        final inRow = find.descendant(
          of: row,
          matching: find.text('Open studio'),
        );
        // Right to left the editor is wider than its words by the caret's room.
        final Rect field;
        if (build == _select) {
          field = tester.getRect(find.text('Open studio').first);
        } else {
          final editor = tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable;
          field = editor
              .getBoxesForSelection(
                const TextSelection(baseOffset: 0, extentOffset: 11),
              )
              .single
              .toRect()
              .shift(editor.localToGlobal(Offset.zero));
        }
        expect(
          begins(tester.getRect(inRow)),
          moreOrLessEquals(begins(field), epsilon: 0.5),
        );
        await clear(tester);
      }
    }
  });

  testWidgets('a list has an edge in the dark, whatever it covers', (
    tester,
  ) async {
    Future<Color?> edge(HyperThemeData theme, {bool card = true}) async {
      final field = SizedBox(width: 300, child: _select());
      await show(tester, theme: theme, card ? HyperCard(child: field) : field);
      await tester.tap(find.byType(HyperSelect<String>));
      await wait(tester);
      return tester
          .widgetList<HyperSurface>(
            find.descendant(
              of: find.byType(HyperMenuPanel),
              matching: find.byType(HyperSurface),
            ),
          )
          .first
          .face
          .edge;
    }

    final dark = HyperThemeData.dark();
    // A style whose lists have the very colour of its cards.
    final tinted = dark.copyWith(
      colors: dark.colors.copyWith(
        card: const Color(0xFF16294B),
        menu: const Color(0xFF16294B),
      ),
    );
    for (final theme in [dark, tinted]) {
      expect((await edge(theme))?.a, greaterThan(0));
      expect((await edge(theme, card: false))?.a, greaterThan(0));
    }
    expect(await edge(HyperThemeData.light()), isNull);
    await clear(tester);
  });

  testWidgets('without shadows what floats has a line round it', (
    tester,
  ) async {
    // What lies over the page now, each with its line.
    List<Color?> lines() => [
      for (final surface in tester.widgetList<HyperSurface>(
        find.byType(HyperSurface),
      ))
        if (surface.face.lift case HyperLift.low || HyperLift.high)
          surface.face.edge,
    ];

    late BuildContext page;
    final parts = <String, (Widget, Future<void> Function())>{
      'select': (_select(), () => tester.tap(find.text('Open studio'))),
      'combobox': (_combobox(), () => tester.tap(find.byType(EditableText))),
      'menu': (
        HyperMenu(
          entries: [HyperMenuEntry(label: 'Archive', onPressed: () {})],
          builder: (context, anchor) =>
              HyperButton(onPressed: anchor.toggle, child: const Text('More')),
        ),
        () => tester.tap(find.byType(HyperButton)),
      ),
      'calendar': (
        HyperDatePicker(
          labelText: 'Due',
          value: DateTime(2026, 12, 29),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onChanged: (_) {},
        ),
        () => tester.tap(find.byType(HyperIcon).first),
      ),
      'popover': (
        HyperPopover(
          builder: (context, anchor) =>
              HyperButton(onPressed: anchor.toggle, child: const Text('Open')),
          content: (context, close) => const Text('Filters'),
        ),
        () => tester.tap(find.byType(HyperButton)),
      ),
      'tooltip': (
        const HyperTooltip(message: 'Archive', child: Text('More')),
        () => tester.longPress(find.text('More')),
      ),
      'toast': (
        Builder(
          builder: (context) {
            page = context;
            return const Text('Page');
          },
        ),
        () async => showHyperToast(page, const Text('Saved')),
      ),
      'bar of tools': (
        const HyperToolbar(isFloating: true, children: [Text('Bold')]),
        () async {},
      ),
    };
    for (final isDark in [false, true]) {
      final own = isDark ? HyperThemeData.dark() : HyperThemeData.light();
      final flat = own.copyWith(
        feel: own.feel.copyWith(lift: 0, glass: HyperGlass.off),
      );
      for (final MapEntry(key: name, value: (part, open)) in parts.entries) {
        await show(tester, theme: flat, part, size: const Size(900, 874));
        await open();
        await wait(tester);
        expect(lines(), isNotEmpty, reason: name);
        expect(lines(), everyElement(isNotNull), reason: name);
        await show(tester, theme: own, part, size: const Size(900, 874));
        await open();
        await wait(tester);
        if (!isDark) {
          expect(lines(), everyElement(isNull), reason: '$name, with shadows');
        }
      }
    }
    await clear(tester);
  });

  testWidgets('a month is as wide as its field at a desk', (tester) async {
    for (final (field, month) in [
      (308.0, 308.0),
      (360.0, 360.0),
      (700.0, 322.0),
    ]) {
      await show(
        tester,
        size: const Size(1440, 900),
        width: field,
        HyperDatePicker(
          value: DateTime(2026, 11, 20),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
      );
      final mouse = await _press(tester, find.byType(HyperDatePicker));
      await wait(tester);
      expect(
        tester.getSize(find.byType(HyperFloating)).width,
        moreOrLessEquals(month, epsilon: 0.5),
        reason: '$field',
      );
      await mouse.removePointer();
    }
    await clear(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a field whose style has no line draws none in any state', (
    tester,
  ) async {
    const bare = HyperStyle(side: WidgetStatePropertyAll(BorderSide.none));
    Future<BorderSide?> line({String? errorText, bool focused = false}) async {
      await show(
        tester,
        HyperTextField(style: bare, errorText: errorText, autofocus: focused),
      );
      return tester
          .widgetList<HyperSurface>(find.byType(HyperSurface))
          .map((surface) => surface.face.rim)
          .nonNulls
          .single;
    }

    expect(await line(), BorderSide.none);
    expect(await line(focused: true), BorderSide.none);
    expect(await line(errorText: 'At most 8 letters'), BorderSide.none);
    await clear(tester);
  });
}
