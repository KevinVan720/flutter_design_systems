// Civic's palette and the five the docs site gives to copy (palettes.dart):
// each palette's action is none of the colours Civic keeps for a meaning (a success's green, an
// error's red, the focus's yellow); a picker's swatch is the action it
// gives, its label and id its own, and an app's stored id finds it again.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

double _hueGap(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  const ids = ['civic', 'harbour', 'indigo', 'heather', 'plum', 'slate'];

  test('there are six, civic the first, each named', () {
    final palettes = civicPalettes;
    expect([for (final p in palettes) p.id], ids);
    expect({for (final p in palettes) p.label}, hasLength(6));
    for (final b in Brightness.values) {
      expect(civicPreset('civic', b), CivicThemeData.from(brightness: b));
      expect(
        CivicThemeData.light(),
        CivicThemeData.from(brightness: Brightness.light),
      );
      for (final p in palettes) {
        final t = CivicThemeData.fromPalette(p, b);
        // The swatch a picker draws is the action the palette gives.
        expect(p.swatchesFor(b), [t.action], reason: '${p.id} ${b.name}');
      }
    }
  });

  test("an app's own palette gives its first swatch as the action", () {
    const own = RawNamedPalette(
      id: 'moss',
      label: 'Moss',
      swatches: [Color(0xFF3B5D2A)],
      darkSwatches: [Color(0xFFB9D7A4)],
    );
    for (final b in Brightness.values) {
      final t = CivicThemeData.fromPalette(own, b);
      expect(
        t,
        CivicThemeData.from(brightness: b, action: own.swatchesFor(b).first),
      );
    }
  });

  test('a palette with a page and words of its own has its lists, rules and '
      'quiet words between the two, as far as Civic has them', () {
    List<Color> between(CivicThemeData t) => [
      t.surface,
      t.textSecondary,
      t.textDisabled,
      t.border,
      t.rule,
      t.floatingEdge,
      t.disabledFill,
      t.toneOf(CivicTone.neutral).$1,
    ];
    // How far a colour is from another, its three channels together.
    double apart(Color a, Color b) =>
        ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) * 255;
    for (final b in Brightness.values) {
      final civic = CivicThemeData.from(brightness: b);
      RawNamedPalette of(List<Color> swatches) => RawNamedPalette(
        id: 'own',
        label: 'Own',
        swatches: swatches,
        darkSwatches: swatches,
      );
      // Civic's own page and words give Civic's own.
      final same = CivicThemeData.fromPalette(
        of([
          civic.action,
          civic.scaffoldBackground,
          civic.background,
          civic.textPrimary,
        ]),
        b,
      );
      for (final (i, colour) in between(same).indexed) {
        expect(
          apart(colour, between(civic)[i]),
          lessThan(16),
          reason: '${b.name} $i',
        );
      }
      // A brown page has brown ones: more red than blue, all of them.
      final brown = CivicThemeData.fromPalette(
        of(
          b == Brightness.dark
              ? const [
                  Color(0xFFE6B98C),
                  Color(0xFF15110D),
                  Color(0xFF1F1913),
                  Color(0xFFEDE4D6),
                ]
              : const [
                  Color(0xFF6B3A1F),
                  Color(0xFFF1EADF),
                  Color(0xFFFFFBF4),
                  Color(0xFF2B1D12),
                ],
        ),
        b,
      );
      for (final (i, colour) in between(brown).indexed) {
        expect(colour.r, greaterThan(colour.b), reason: '${b.name} $i');
      }
      for (final ground in [brown.background, brown.surface]) {
        expect(
          RawPalette.contrastRatio(brown.textSecondary, ground),
          greaterThan(4.5),
        );
      }
    }
  });

  for (final b in Brightness.values) {
    for (final id in ids) {
      test('$id (${b.name}) means nothing else', () {
        final t = civicPreset(id, b);
        expect(t.danger, CivicThemeData.from(brightness: b).danger);
        expect(t.success, CivicThemeData.from(brightness: b).success);
        expect(t.focus, CivicThemeData.from(brightness: b).focus);
        if (RawHct.fromColor(t.action).chroma > 16) {
          for (final kept in [t.success, t.danger, t.focus]) {
            expect(_hueGap(t.action, kept), greaterThan(30), reason: '$kept');
          }
        }
      });
    }
  }

  test('the tones stay apart in every palette, by day and by night', () {
    for (final b in Brightness.values) {
      for (final p in civicPalettes) {
        final t = CivicThemeData.fromPalette(p, b);

        final where = '${p.id} ${b.name}';
        // Each meaning a hue of its own, apart from the action's too.
        final hues = [
          for (final tone in CivicTone.values)
            if (tone != CivicTone.neutral) t.toneOf(tone).$1,
        ];
        for (var i = 0; i < hues.length; i++) {
          for (var j = i + 1; j < hues.length; j++) {
            expect(_hueGap(hues[i], hues[j]), greaterThan(30), reason: where);
          }
        }
      }
    }
  });

  test('the chromatic palettes stand apart in hue', () {
    for (final b in Brightness.values) {
      final actions = [
        for (final id in ids)
          if (RawHct.fromColor(civicPreset(id, b).action).chroma > 16)
            civicPreset(id, b).action,
      ];
      for (var i = 0; i < actions.length; i++) {
        for (var j = i + 1; j < actions.length; j++) {
          expect(_hueGap(actions[i], actions[j]), greaterThan(15));
        }
      }
    }
  });

  test('each palette has its own action', () {
    for (final b in Brightness.values) {
      final actions = {for (final id in ids) civicPreset(id, b).action};
      expect(actions, hasLength(6));
    }
  });
}
