// What every design system on ui_core is held to: parts that fill the width they
// are given, Tab that brings a control into view, a palette whose field stays
// where it is, an app's own typefaces, page dots, a dialog's buttons, choices
// by the keyboard and the pointer over what a mouse drags.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

Widget _app(Widget home) =>
    BacklitApp(debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    BacklitButton(onPressed: onPressed, child: Text(label));

Widget _opens(void Function(BuildContext context) show) => Center(
  child: Builder(builder: (context) => _button('Open', () => show(context))),
);

const _letters = ['A', 'B', 'C', 'D'];

typedef _Choice = Widget Function(String? value, ValueChanged<String> choose);

void main() {
  loadTheLight();

  final wide = <String, (Widget Function(), {bool ofItsOwn})>{
    'a progress bar': (
      () => const BacklitProgressBar(value: .5),
      ofItsOwn: false,
    ),
    'a text field': (() => const BacklitTextField(), ofItsOwn: false),
    'a slider': (
      () => BacklitSlider(value: .5, onChanged: (_) {}),
      ofItsOwn: false,
    ),
    'a range slider': (
      () => BacklitRangeSlider(
        values: const BacklitRangeValues(.3, .7),
        onChanged: (_) {},
      ),
      ofItsOwn: false,
    ),
    'a placeholder': (() => const BacklitSkeleton(), ofItsOwn: false),
    'a meter': (() => const BacklitMeter(value: .5), ofItsOwn: false),
    'a ruler': (
      () => BacklitRulerPicker(value: 50, onChanged: (_) {}),
      ofItsOwn: false,
    ),
    'a line': (() => const BacklitDivider(), ofItsOwn: false),
  };
  for (final MapEntry(key: name, value: (part, :ofItsOwn)) in wide.entries) {
    testWidgets('$name fills the width it is given', (tester) async {
      expect(
        await DesignFillWidthCheck(
          label: name,
          host: _app,
          part: part,
          ofItsOwn: ofItsOwn,
        ).check(tester),
        hasNoDesignProblems,
      );
    });
  }

  testWidgets('Tab brings a control scrolled out of sight into view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 1; i <= 15; i++) _button('Row $i', () {}),
              BacklitRadioGroup<String>(
                options: const ['Day', 'Week'],
                groupValue: 'Day',
                labelOf: (v) => v,
                onChanged: (_) {},
              ),
              BacklitSegmentedButton<String>(
                segments: const [
                  BacklitSegment(value: 'week', label: 'Week'),
                  BacklitSegment(value: 'month', label: 'Month'),
                ],
                value: 'week',
                onChanged: (_) {},
              ),
              for (var i = 16; i <= 30; i++) _button('Row $i', () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(const DesignFocusInViewCheck()),
      hasNoDesignProblems,
    );
  });

  for (final size in const [Size(1440, 900), Size(402, 874)]) {
    testWidgets("the command palette's field stays where it opened, "
        '${size.width.round()} wide', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          _opens(
            (context) => showBacklitCommandPalette(
              context,
              commands: [
                for (var i = 0; i < 12; i++)
                  BacklitCommand(label: 'Command $i', onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(
          const DesignPaletteFieldCheck(queries: ['11', 'zzzz']),
        ),
        hasNoDesignProblems,
      );
    });
  }

  testWidgets("an app's own typefaces keep their names", (tester) async {
    BacklitStyle inFace(String family) => BacklitStyle(
      textStyle: WidgetStatePropertyAll(TextStyle(fontFamily: family)),
    );
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      BacklitApp(
        theme: BacklitThemeData.light().copyWith(
          buttonStyle: inFace('Mine Theme'),
        ),
        home: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Oat loaf',
              style: TextStyle(
                fontFamily: 'Mine',
                fontFamilyFallback: ['Mine Arabic'],
              ),
            ),
            const Text(
              'Rye loaf',
              style: TextStyle(fontFamily: 'Mine', package: 'my_fonts'),
            ),
            BacklitButton(
              onPressed: () {},
              style: inFace('Mine Button'),
              child: const Text('Bake'),
            ),
            _button('Cool', () {}),
            BacklitTextField(
              labelText: 'Loaf',
              controller: typed,
              style: inFace('Mine Field'),
            ),
          ],
        ),
      ),
    );
    expect(
      await tester.runDesignCheck(
        const DesignFontFamilyCheck(
          families: [
            'Mine',
            'Mine Arabic',
            'packages/my_fonts/Mine',
            'Mine Button',
            'Mine Theme',
            'Mine Field',
          ],
        ),
      ),
      hasNoDesignProblems,
    );
  });

  for (final (name, theme) in [
    ('dark', BacklitThemeData.dark()),
    ('light', BacklitThemeData.light()),
    ('dark, no light', BacklitThemeData.dark(effects: BacklitEffects.plain)),
    ('light, no light', BacklitThemeData.light(effects: BacklitEffects.plain)),
  ]) {
    for (final pressed in [false, true]) {
      testWidgets('page dots show, $name${pressed ? ', to press' : ''}', (
        tester,
      ) async {
        await tester.pumpWidget(
          BacklitApp(
            theme: theme,
            home: Center(
              child: BacklitPageDots(
                pageCount: 5,
                page: 1,
                onPageChanged: pressed ? (_) {} : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final report = await tester.runDesignCheck(
          const DesignPageDotsCheck(dots: BacklitPageDots),
        );
        expect(report.advisories.length, greaterThanOrEqualTo(4));
        // The open page's shows by its light and its length.
        expect(
          report.problems.where((line) => !line.startsWith('page dot 2 of 5')),
          isEmpty,
        );
      });
    }
  }

  for (final actions in const [
    ['Keep', 'Delete'],
    ['Cancel', 'Discard', 'Save changes'],
  ]) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets("a dialog's ${actions.join(', ')}, ${width.round()} wide, "
            'text $scale', (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = Size(width, 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            _app(
              _opens(
                (context) => showBacklitDialog<void>(
                  context: context,
                  builder: (context) => BacklitDialog(
                    title: const Text('Leave without saving?'),
                    content: const Text('Your changes to this task go.'),
                    actions: [
                      for (final (i, a) in actions.indexed)
                        i == actions.length - 1
                            ? BacklitButton.primary(
                                onPressed: () {},
                                child: Text(a),
                              )
                            : _button(a, () {}),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          DesignDialogActionsCheck(actions: actions)
              .check(tester.element(find.byType(BacklitDialog)))
              .verify();
        });
      }
    }
  }

  final choices = <String, _Choice>{
    'radios': (value, choose) => BacklitRadioGroup<String>(
      options: _letters,
      groupValue: value,
      labelOf: (o) => o,
      isEnabled: (o) => o != 'B',
      onChanged: choose,
      semanticLabel: 'Letters',
    ),
    'radios in a row': (value, choose) => BacklitRadioGroup<String>(
      options: _letters,
      groupValue: value,
      labelOf: (o) => o,
      isEnabled: (o) => o != 'B',
      onChanged: choose,
      direction: Axis.horizontal,
      semanticLabel: 'Letters',
    ),
    'segments': (value, choose) => BacklitSegmentedButton<String>(
      segments: [for (final o in _letters) BacklitSegment(value: o, label: o)],
      value: value ?? 'A',
      onChanged: choose,
      semanticLabel: 'Letters',
    ),
  };
  for (final MapEntry(key: name, value: choice) in choices.entries) {
    for (final direction in TextDirection.values) {
      for (final start in name == 'segments' ? ['C'] : ['C', null, 'B']) {
        testWidgets('$name by the keyboard, ${direction.name}, '
            '${start ?? 'none'} chosen', (tester) async {
          final before = FocusNode();
          addTearDown(before.dispose);
          var value = start;
          await tester.pumpWidget(
            _app(
              Directionality(
                textDirection: direction,
                child: Column(
                  children: [
                    BacklitButton(
                      focusNode: before,
                      onPressed: () {},
                      child: const Text('Before'),
                    ),
                    StatefulBuilder(
                      builder: (context, setState) => KeyedSubtree(
                        key: const ValueKey('choices'),
                        child: choice(value, (v) => setState(() => value = v)),
                      ),
                    ),
                    _button('After', () {}),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          (await const DesignRadioGroupCheck().check(
            tester.element(find.byKey(const ValueKey('choices'))),
            before: before,
            sendKeyEvent: tester.sendKeyEvent,
            pump: tester.pump,
          )).verify();
        });
      }
    }
  }

  final dragged = <String, Widget Function()>{
    'a slider': () => BacklitSlider(value: .4, onChanged: (_) {}),
    'a slider, off': () => const BacklitSlider(value: .4, onChanged: null),
    'a range slider': () => BacklitRangeSlider(
      values: const BacklitRangeValues(.2, .6),
      onChanged: (_) {},
    ),
    'rows to reorder': () => SizedBox(
      height: 260,
      child: BacklitReorderableList<String>(
        items: const ['Park', 'Market', 'Pier'],
        labelOf: (stop) => stop,
        onReorder: (from, to) {},
        itemBuilder: (context, stop) => BacklitListTile(title: Text(stop)),
      ),
    ),
  };
  for (final MapEntry(key: name, value: part) in dragged.entries) {
    testWidgets('the pointer over $name', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1440, 960);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              key: const ValueKey('part'),
              width: 420,
              child: part(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      (await const DesignDragCursorCheck().check(
        tester.element(find.byKey(const ValueKey('part'))),
        sendEventToBinding: tester.sendEventToBinding,
        pump: tester.pump,
      )).verify();
    });
  }
}
