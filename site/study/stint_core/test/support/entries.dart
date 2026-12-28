import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

/// The entries Tally asks about stand the same way: the project of each beside its
/// name, which has two lines at most, or that of each under it.
void checkEntries(StudioTester studio) {
  for (final (width, scale) in [
    (360.0, 1.0),
    (402.0, 1.0),
    (402.0, 2.0),
    (1024.0, 1.0),
    (1440.0, 1.0),
  ]) {
    for (final language in StintLanguage.values) {
      testWidgets('Tally\'s entries stand the same way at ${width.round()}, '
          '${(scale * 100).round()} %, in ${language.name}', (tester) async {
        await studio.open(
          tester,
          'page=chat&id=tally&lang=${language.name}&scale=$scale',
          width: width,
        );
        final w = StintWords(language);
        final ways = <String>{};
        for (final entry in looseEntries) {
          final name = w.text(entry.note);
          final words = tester.renderObject<RenderParagraph>(drawn(name).last);
          final place = words.localToGlobal(Offset.zero) & words.size;
          final project = placeOf(
            control(starting(w.projectOf(name))).evaluate().last,
          );
          ways.add(project.top < place.bottom ? 'beside' : 'under');
          expect(
            words.size.height,
            lessThan(words.getDryLayout(const BoxConstraints()).height * 2.5),
            reason: '"$name" has more than two lines',
          );
          expect(
            words.getMinIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(words.size.width + .5),
            reason: '"$name" is broken inside a word',
          );
        }
        expect(ways, hasLength(1), reason: 'one each way');
      });
    }
  }
}
