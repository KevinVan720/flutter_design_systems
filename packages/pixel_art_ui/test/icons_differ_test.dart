import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  test('no two icons are drawn alike', () {
    final icons = PixelIcons.all.values.toList();
    final alike = [
      for (final (i, icon) in icons.indexed)
        for (final other in icons.skip(i + 1))
          if (listEquals(icon.rows, other.rows)) {icon.name, other.name},
    ];
    // A minus takes something away, and marks a box that is neither ticked nor
    // empty.
    expect(alike, [
      {'indeterminate', 'remove'},
    ]);
  });
}
