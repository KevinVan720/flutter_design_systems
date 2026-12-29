import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The renderer has shaders for the blur of a rounded box and of a circle. Any other outline it blurs in passes of their own, anew in every
// frame, which a page of cards is slow with.
void main() {
  test('nothing under lib/ blurs a free outline', () {
    final found = <String>[];
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final code = f.readAsStringSync();
      for (final m in 'drawPath('.allMatches(code)) {
        var at = m.end, open = 1;
        while (open > 0) {
          open += switch (code[at++]) {
            '(' => 1,
            ')' => -1,
            _ => 0,
          };
        }
        if (code.substring(m.end, at).contains('maskFilter')) {
          found.add(
            '${f.uri.pathSegments.last}: ${code.substring(0, m.start).split('\n').length}',
          );
        }
      }
    }
    expect(found, isEmpty);
  });
}
