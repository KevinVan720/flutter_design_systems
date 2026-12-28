// Streamline's presets (example/lib/presets): each builds in light and in dark mode, its style
// carries no colours, and it draws.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import '../example/lib/presets/streamline_presets.dart';

void main() {
  StreamlinePreset preset(String id) =>
      streamlinePresets.singleWhere((p) => p.id == id);

  test("the README names the example's presets and their file", () {
    const path = 'example/lib/presets/streamline_presets.dart';
    final readme = File('README.md').readAsStringSync();
    expect(readme, contains('`$path`'));
    for (final p in streamlinePresets.skip(1)) {
      expect(readme, contains(p.name), reason: p.name);
    }
  });

  test('every preset builds in light and in dark mode, each its own', () {
    for (final b in Brightness.values) {
      final own = b == Brightness.dark
          ? StreamlineThemeData.dark()
          : StreamlineThemeData.light();
      expect(streamlinePresets.first.theme(b), own);
      final seen = {own};
      for (final p in streamlinePresets.skip(1)) {
        final theme = p.theme(b);
        expect(theme.colors.brightness, b, reason: p.name);
        expect(seen.add(theme), isTrue, reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
      }
    }
  });

  test('a style carries no colours: in any others it keeps the rest', () {
    for (final p in streamlinePresets) {
      for (final b in Brightness.values) {
        final brand = StreamlineColors.from(
          brightness: b,
          accent: b == Brightness.dark
              ? const Color(0xFF5EEAD4)
              : const Color(0xFF0F766E),
        );
        final worn = p.style(brand), own = p.theme(b);
        expect(worn.colors, brand, reason: p.name);
        expect(p.style(own.colors), own, reason: p.name);
        expect(worn.effects, own.effects, reason: p.name);
        expect(worn.shapes, own.shapes, reason: p.name);
      }
    }
  });

  test('Brushed is satin with no reflection and no ornament', () {
    final theme = preset('brushed').theme(Brightness.light);
    expect(theme.effects.finish, StreamlineFinish.satin);
    expect(theme.effects.reflection, 0);
    expect(theme.effects.ornament, isFalse);
  });

  for (final p in streamlinePresets) {
    for (final b in Brightness.values) {
      for (final width in const [402.0, 1440.0]) {
        testWidgets('${p.name} at ${width.toInt()} by ${b.name} builds', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            StreamlineApp(
              brightness: b,
              theme: p.theme(Brightness.light),
              darkTheme: p.theme(Brightness.dark),
              home: Center(
                child: SizedBox(
                  width: 320,
                  child: StreamlineCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StreamlineButton.primary(
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                        StreamlineButton(
                          onPressed: () {},
                          child: const Text('Cancel'),
                        ),
                        StreamlineCheckbox(value: true, onChanged: (_) {}),
                        StreamlineSwitch(value: true, onChanged: (_) {}),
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
