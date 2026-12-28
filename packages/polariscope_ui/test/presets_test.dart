// Polariscope's presets (example/lib/presets): each builds in light and in dark mode, its style
// carries no colours but a dye's, and it draws.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import '../example/lib/presets/polariscope_presets.dart';

void main() {
  PolariscopePreset preset(String id) =>
      polariscopePresets.singleWhere((p) => p.id == id);

  test("the README names the example's presets and their file", () {
    const path = 'example/lib/presets/polariscope_presets.dart';
    final readme = File('README.md').readAsStringSync();
    expect(readme, contains('`$path`'));
    for (final p in polariscopePresets.skip(1)) {
      expect(readme, contains(p.name), reason: p.name);
    }
  });

  test('every preset builds in light and in dark mode, each its own', () {
    for (final b in Brightness.values) {
      final own = b == Brightness.dark
          ? PolariscopeThemeData.dark()
          : PolariscopeThemeData.light();
      expect(polariscopePresets.first.theme(b), own);
      final seen = {own};
      for (final p in polariscopePresets.skip(1)) {
        final theme = p.theme(b);
        expect(theme.colors.brightness, b, reason: p.name);
        expect(seen.add(theme), isTrue, reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
      }
    }
  });

  test(
    'a style carries no colours but its dye: in any others it keeps the rest',
    () {
      for (final p in polariscopePresets) {
        for (final b in Brightness.values) {
          final brand = PolariscopeColors.from(
            brightness: b,
            key: b == Brightness.dark
                ? const Color(0xFF5EEAD4)
                : const Color(0xFF0F766E),
          );
          final worn = p.style(brand), own = p.theme(b);
          final ink = own.dye.inkFor(b);
          expect(
            worn.colors,
            brand.copyWith(key: ink?.$1, onKey: ink?.$2),
            reason: p.name,
          );
          expect(p.style(own.colors), own, reason: p.name);
          expect(worn.effects, own.effects, reason: p.name);
          expect(worn.dye, own.dye, reason: p.name);
        }
      }
    },
  );

  test('Amber dyes the plastic and calms its bands', () {
    for (final b in Brightness.values) {
      final theme = preset('amber').theme(b);
      expect(theme.dye, PolariscopeDye.amber);
      expect(theme.effects.bands, PolariscopeBands.calm);
    }
  });

  for (final p in polariscopePresets) {
    for (final b in Brightness.values) {
      for (final width in const [402.0, 1440.0]) {
        testWidgets('${p.name} at ${width.toInt()} by ${b.name} builds', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            PolariscopeApp(
              brightness: b,
              theme: p.theme(Brightness.light),
              darkTheme: p.theme(Brightness.dark),
              home: Center(
                child: SizedBox(
                  width: 320,
                  child: PolariscopeCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PolariscopeButton.primary(
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                        PolariscopeButton(
                          onPressed: () {},
                          child: const Text('Cancel'),
                        ),
                        PolariscopeCheckbox(value: true, onChanged: (_) {}),
                        PolariscopeSwitch(value: true, onChanged: (_) {}),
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
