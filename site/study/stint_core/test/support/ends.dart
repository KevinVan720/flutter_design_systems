import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

/// A sign without a face that ends a line may end on the line's edge, its slot
/// over it. All of the slot hears a press then: a finger just past the edge, too.
/// The way to a question's talk, the pencil of a project and the dots of a task.
void checkEnds(StudioTester studio) {
  for (final (width, language) in [
    (402.0, StintLanguage.en),
    (402.0, StintLanguage.ar),
    (1440.0, StintLanguage.en),
    (1440.0, StintLanguage.ar),
  ]) {
    final w = StintWords(language), phone = width < 600;
    int fields(WidgetTester tester) =>
        find.byType(EditableText).evaluate().length;
    for (final (name, query, before, sign, done) in [
      (
        'the way to a talk',
        'today',
        null,
        starting(w.openTheTalkIn('').trim()),
        (WidgetTester tester) => fields(tester) > 0,
      ),
      (
        'a project\'s pencil',
        'project&id=guide',
        // A tab may say which of how many it is.
        phone ? starting(w.aboutIt) : null,
        starting(w.editProject),
        (WidgetTester tester) => fields(tester) > 1,
      ),
      if (!phone)
        (
          'a task\'s dots',
          'tasks&layout=list',
          null,
          starting(w.actions),
          (WidgetTester tester) => words(tester).contains(w.selectSeveral),
        ),
    ]) {
      testWidgets('all of the slot of $name hears a press, at '
          '${width.round()} in ${language.name}', (tester) async {
        for (final from in [0.0, .5, 1.0]) {
          await studio.open(
            tester,
            'page=$query&lang=${language.name}',
            width: width,
          );
          if (before != null) await press(tester, before);
          expect(done(tester), isFalse);
          final slot = placeOf(control(sign).evaluate().first).deflate(1);
          await tester.tapAt(
            Offset(slot.left + slot.width * from, slot.center.dy),
          );
          await settle(tester);
          expect(done(tester), isTrue, reason: '$from of the way along');
        }
      });
    }
  }
}
