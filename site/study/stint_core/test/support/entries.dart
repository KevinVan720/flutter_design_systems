import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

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

/// Where a time of day stands on a [key] of its own, the keys of "Starts" and
/// "Ends" have air between them and are as wide as each other. A look draws a
/// key's [bezel] outside its box.
void checkTimeKeys(StudioTester studio, Type key, {double bezel = 0}) {
  testWidgets('the keys of an entry\'s times stand apart', (tester) async {
    for (final width in [390.0, 1280.0]) {
      await studio.open(tester, 'page=time', width: width);
      final host = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      // ignore: unawaited_futures
      host.addTime();
      await settle(tester);
      Rect keyOf(String time) => tester.getRect(
        find.ancestor(of: find.text(time), matching: find.byType(key)).last,
      );
      final starts = keyOf('09:00'), ends = keyOf('10:00');
      final reason = 'at ${width.round()}';
      expect(
        ends.top - starts.bottom - 2 * bezel,
        greaterThanOrEqualTo(8),
        reason: reason,
      );
      expect(
        ends.width,
        moreOrLessEquals(starts.width, epsilon: .1),
        reason: reason,
      );
      expect(
        ends.left,
        moreOrLessEquals(starts.left, epsilon: .1),
        reason: reason,
      );
    }
  });
}
