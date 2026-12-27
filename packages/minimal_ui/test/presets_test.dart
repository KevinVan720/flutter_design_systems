// Minimal's style presets (example/lib/presets), each a style and its own
// colours: each builds by day and by night and differs from the look's own in
// more than colour; each style keeps the colours of the palette under it, and
// each palette drawn for one gives a theme of its own; Console and Paper keep
// the look's laws, the others what every preset keeps; each is drawn on
// Ritual's Today at a phone's width and a desk's, in its own colours and over
// another palette (goldens/presets, the presets sheet), with its chosen row,
// chip, tab, segment and destination beside their unchosen neighbours, and its
// controls alone as a strip the sheet sets beside the other presets'.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import '../example/lib/kit_gallery/apps/habits_app.dart';
import '../example/lib/presets/minimal_presets.dart';
import 'manifest_fonts.dart';
import 'support/parts_board.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// The palette a style is also drawn over: a green an app grows from one
/// accent.
MinimalThemeData _grove(Brightness b) =>
    MinimalThemeData.from(primary: const Color(0xFF2F6A4F), brightness: b);

final _palettes = <(String, MinimalThemeData Function(Brightness))>[
  ('standard', MinimalThemeData.standard),
  ('grove', _grove),
];

/// The part themes an app might give a corner or a shape through.
List<MinimalStyle?> _parts(MinimalThemeData t) {
  final c = t.components;
  return [
    c.primaryButton,
    c.secondaryButton,
    c.ghostButton,
    c.destructiveButton,
    c.iconButton,
    c.textField,
    c.select,
    c.chip,
    c.checkbox,
    c.radio,
    c.switchTheme,
    c.segmentedButton,
    c.card,
    c.listSection,
    c.tabBar,
    c.navigationBar,
  ];
}

Future<void> _pump(
  WidgetTester tester,
  MinimalThemeData theme,
  Widget home,
) async {
  await tester.pumpWidget(
    MinimalApp(
      debugShowCheckedModeBanner: false,
      light: theme,
      dark: theme,
      brightness: theme.brightness,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadManifestFonts);

  test(
    "the README names the example's presets and the file that builds them",
    () {
      const path = 'example/lib/presets/minimal_presets.dart';
      final readme = File('README.md')
          .readAsStringSync()
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(readme, contains('`$path`'));
      for (final preset in minimalPresets.skip(1)) {
        expect(readme, contains(preset.name), reason: preset.name);
      }
    },
  );

  test("a style keeps the palette's colours", () {
    for (final b in Brightness.values) {
      for (final (id, palette) in _palettes) {
        final under = palette(b);
        for (final preset in minimalPresets) {
          final styled = preset.style(under);
          final why = '${preset.name} on $id';
          expect(styled.brightness, b, reason: why);
          expect(styled.colors, under.colors, reason: why);
        }
      }
    }
  });

  test('every preset builds by day and by night, each its own', () {
    expect(minimalPresets, hasLength(7));
    expect(minimalPresets.map((p) => p.id).toSet(), hasLength(7));
    for (final b in Brightness.values) {
      final own = minimalPresets.first.theme(b);
      expect(own, MinimalThemeData.standard(b));
      for (final preset in minimalPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme.colors, isNot(own.colors), reason: preset.name);
        // More than colour: the style alone changes the look's own theme.
        expect(preset.style(own), isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
      }
    }
  });

  test('a preset offers its own colours first among its palettes', () {
    final ids = [
      for (final preset in minimalPresets)
        for (final palette in preset.palettes) palette.id,
    ];
    expect(ids.toSet(), hasLength(ids.length));
    for (final b in Brightness.values) {
      for (final preset in minimalPresets) {
        if (preset.palettes.isEmpty) continue;
        final themes = [
          for (final palette in preset.palettes)
            minimalPresetPalette(palette.id, b),
        ];
        expect(themes.first.colors, preset.colors(b).colors);
        expect(
          themes.map((t) => t.colors).toSet(),
          hasLength(themes.length),
          reason: preset.name,
        );
        for (final theme in themes) {
          expect(theme.brightness, b, reason: theme.id);
        }
      }
    }
  });

  test('the presets differ from each other in more than colour', () {
    final own = MinimalThemeData.standard();
    // What a glance tells apart: corners, height, faces, headings, cards,
    // lines and rules, icon strokes and part sizes.
    List<Object?> glance(MinimalThemeData t) => [
      t.shapeScheme,
      t.density,
      t.typeface,
      t.text.h1.fontWeight,
      t.text.h1.fontSize,
      t.cardTreatment,
      t.hairline,
      t.dividers,
      t.iconStroke,
      t.components,
    ];
    final styles = [
      for (final preset in minimalPresets)
        (preset.name, glance(preset.style(own))),
    ];
    for (final (i, (a, ga)) in styles.indexed) {
      for (final (b, gb) in styles.skip(i + 1)) {
        final apart = [
          for (final (k, v) in ga.indexed)
            if (v != gb[k]) k,
        ];
        expect(apart.length, greaterThanOrEqualTo(3), reason: '$a vs $b');
      }
    }
  });

  test('every preset keeps its lines fine and its corners even', () {
    for (final b in Brightness.values) {
      for (final preset in minimalPresets) {
        final t = preset.theme(b);
        final why = preset.name;
        // Hairlines, never heavier; a stroke Lucide cuts.
        expect(t.hairline, lessThanOrEqualTo(1), reason: why);
        expect(t.borderWidth, lessThanOrEqualTo(1), reason: why);
        expect(t.iconStroke, inInclusiveRange(1.5, 2), reason: why);
        // A density step the look draws.
        expect(t.density.vertical, inInclusiveRange(-2, 2), reason: why);
        expect(t.density.horizontal, inInclusiveRange(-2, 2), reason: why);
        // The same corner on every side: a part takes the scale's, a
        // capsule or a line.
        for (final part in _parts(t)) {
          expect(part?.borderRadius, isNull, reason: why);
          expect(part?.corners, isNull, reason: why);
          expect(
            part?.shape?.resolve(const {}),
            anyOf(isNull, isA<StadiumBorder>(), isA<LinearBorder>()),
            reason: why,
          );
        }
      }
    }
  });

  test("Console and Paper keep the look's laws", () {
    for (final b in Brightness.values) {
      for (final preset in minimalPresets.where(
        (p) => const {'minimal', 'console', 'paper'}.contains(p.id),
      )) {
        final t = preset.theme(b);
        final why = preset.name;
        expect(
          MinimalThemeData.shapeRanges.contains(t.shapeScheme),
          isTrue,
          reason: why,
        );
        // Flat: nothing on the page casts a shadow; floating layers keep the
        // look's.
        expect(
          t.cardTreatment,
          isNot(MinimalCardTreatment.raised),
          reason: why,
        );
        expect(t.elevation, MinimalElevation.of(b), reason: why);
        for (final part in _parts(t)) {
          expect(part?.shape, isNull, reason: why);
          // A choice said in ink: no part fills its chosen state.
          expect(
            part?.backgroundColor?.resolve({WidgetState.selected}),
            isNull,
            reason: why,
          );
        }
      }
    }
  });

  // The touch floor holds whatever size a preset draws its parts: a 14 px
  // check and a 28 px button keep a 40 px target.
  for (final preset in minimalPresets) {
    testWidgets('${preset.name}: every control keeps a 40 px target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view.physicalSize = partsStripSize * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await _pump(tester, preset.theme(Brightness.light), partsStrip());
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size.square(40),
            link: 'the touch floor',
          ),
        ),
      );
      semantics.dispose();
    });
  }

  for (final preset in minimalPresets) {
    for (final brightness in Brightness.values) {
      final b = brightness.name;
      testWidgets(
        '${preset.name}: chosen parts by $b match their golden',
        (tester) async {
          tester.view.physicalSize = partsBoardSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await _pump(tester, preset.theme(brightness), partsBoard());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/chosen_${preset.id}_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
      testWidgets(
        '${preset.name}: controls by $b match their golden',
        (tester) async {
          tester.view.physicalSize = partsStripSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await _pump(tester, preset.theme(brightness), partsStrip());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/strip_${preset.id}_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
      for (final width in const [390.0, 1440.0]) {
        final w = width.toInt();
        testWidgets(
          '${preset.name}: Ritual at $w by $b matches its golden',
          (tester) async {
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await _pump(
              tester,
              preset.theme(brightness),
              const KitHabitsApp(gallery: null),
            );
            await expectLater(
              find.byType(MinimalApp),
              matchesGoldenFile('goldens/presets/${preset.id}_${w}_$b.png'),
            );
          },
          skip: !_recorded,
          tags: const ['goldens'],
        );
      }
      testWidgets(
        '${preset.name} over grove by $b matches its goldens',
        (tester) async {
          tester.view.physicalSize = partsBoardSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = preset.style(_grove(brightness));
          await _pump(tester, theme, partsBoard());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile(
              'goldens/presets/chosen_${preset.id}_on_grove_$b.png',
            ),
          );
          tester.view.physicalSize = const Size(390, 844) * 2;
          await _pump(tester, theme, const KitHabitsApp(gallery: null));
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/${preset.id}_on_grove_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
