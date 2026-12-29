// Fluent's shared palette can be made with one of its colours changed, and from
// a map of them, as the other colours can. An app that wanted a hue of its own
// had to name all 150.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final own = Fluent2ThemeData.lapis().sharedColors;
  const gold = Color(0xFFFFC400);

  test('copyWith changes the colours it is given and no other', () {
    expect(own.copyWith(), own);
    final copy = own.copyWith(paletteMarigoldBackground3: gold);
    expect(copy.paletteMarigoldBackground3, gold);
    expect(
      {
        for (final MapEntry(key: name, value: color) in copy.toMap().entries)
          if (own.toMap()[name] != color) name,
      },
      {'paletteMarigoldBackground3'},
    );
  });

  test('a map names every colour, and makes the palette again', () {
    expect(Fluent2SharedColors.fromMap(own.toMap()), own);
    final names = own.toMap().keys.toList();
    // Each name is its own field: a colour given to one shows in that one.
    for (final name in names) {
      final changed = Fluent2SharedColors.fromMap({
        ...own.toMap(),
        name: const Color(0x01020304),
      });
      expect(changed.toMap()[name], const Color(0x01020304), reason: name);
      expect(changed, isNot(own), reason: name);
    }
  });
}
