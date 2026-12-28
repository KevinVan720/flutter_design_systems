// Pixel's presets (example/lib/presets): each builds in light and in dark mode, its style
// carries no colours, and it draws.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import '../example/lib/presets/pixel_presets.dart';

void main() {
  PixelPreset preset(String id) => pixelPresets.singleWhere((p) => p.id == id);

  test("the README names the example's presets and their file", () {
    const path = 'example/lib/presets/pixel_presets.dart';
    final readme = File('README.md').readAsStringSync();
    expect(readme, contains('`$path`'));
    for (final p in pixelPresets.skip(1)) {
      expect(readme, contains(p.name), reason: p.name);
    }
  });

  test('every preset builds in light and in dark mode, each its own', () {
    for (final b in Brightness.values) {
      final own = b == Brightness.dark
          ? PixelThemeData.dark()
          : PixelThemeData.light();
      expect(pixelPresets.first.theme(b), own);
      final seen = {own};
      for (final p in pixelPresets.skip(1)) {
        final theme = p.theme(b);
        expect(theme.colors.brightness, b, reason: p.name);
        expect(seen.add(theme), isTrue, reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
        expect(PixelThemeData.lerp(own, theme, 1), theme, reason: p.name);
      }
    }
  });

  test("a preset's palettes begin with its own colours, each its own", () {
    for (final preset in pixelPresets) {
      if (preset.palettes.isEmpty) continue;
      for (final b in Brightness.values) {
        final colors = [
          for (final palette in preset.palettes)
            pixelPresetPalette(palette.id, b),
        ];
        expect(colors.first, preset.colors(b), reason: preset.name);
        expect(colors.toSet(), hasLength(colors.length), reason: preset.name);
      }
    }
  });

  test('a style carries no colours: in any others it keeps the rest', () {
    for (final p in pixelPresets) {
      for (final b in Brightness.values) {
        final brand = PixelColors.from(
          brightness: b,
          fill: b == Brightness.dark
              ? const Color(0xFF5EEAD4)
              : const Color(0xFF0F766E),
        );
        final worn = p.style(brand), own = p.theme(b);
        expect(worn.colors, brand, reason: p.name);
        expect(p.style(own.colors), own, reason: p.name);
        expect(worn.pixelSize, own.pixelSize, reason: p.name);
        expect(worn.relief, own.relief, reason: p.name);
      }
    }
  });

  test('Chunky is a pixel of 3 and nothing else', () {
    final chunky = preset('chunky');
    for (final b in Brightness.values) {
      expect(
        chunky.theme(b).copyWith(pixelSize: 2),
        pixelPresets.first.theme(b),
      );
      expect(chunky.theme(b).pixelSize, 3);
    }
  });

  test("Handheld's colours are four greens alone", () {
    final greens = {
      const Color(0xFFC8D67A),
      const Color(0xFF9BBC0F),
      const Color(0xFF1F4D1F),
      const Color(0xFF0F380F),
    };
    for (final b in Brightness.values) {
      final c = preset('handheld').theme(b).colors;
      expect(greens, containsAll({c.background, c.text, c.textMuted, c.focus}));
      for (final r in [
        c.surface,
        c.well,
        c.key,
        c.fill,
        c.success,
        c.warning,
        c.info,
        c.danger,
      ]) {
        expect(
          greens,
          containsAll({r.light, r.face, r.shade, r.band, r.edge, r.onFace}),
        );
        expect(r.onFace, isNot(r.face));
      }
    }
  });

  for (final p in pixelPresets) {
    for (final b in Brightness.values) {
      for (final width in const [402.0, 1440.0]) {
        testWidgets('${p.name} at ${width.toInt()} by ${b.name} builds', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            PixelApp(
              brightness: b,
              theme: p.theme(Brightness.light),
              darkTheme: p.theme(Brightness.dark),
              home: Center(
                child: SizedBox(
                  width: 320,
                  child: PixelCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PixelButton.primary(
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                        PixelButton(
                          onPressed: () {},
                          child: const Text('Cancel'),
                        ),
                        PixelCheckbox(value: true, onChanged: (_) {}),
                        PixelSwitch(value: true, onChanged: (_) {}),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }
}
