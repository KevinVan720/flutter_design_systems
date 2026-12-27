import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

// A window that widens and narrows again comes to rest, through a phone's app, an iPad's and a Mac's: no part keeps asking for frames.
void main() {
  for (final (name, page) in const [
    ('Today', 'page=today'),
    ('Tasks with a task open', 'page=tasks&layout=list'),
    ('a project', 'page=project&id=guide'),
    ('Time', 'page=time'),
    ('Settings', 'page=settings'),
  ]) {
    testWidgets('$name comes to rest at 390, 834, 1440 and 390 again', (tester) async {
      const studio = StudioTester(stint, loadFonts: loadFaces);
      // Nothing runs that would go on by itself: no agent at work, no timer.
      final kept = StintRepository(clock: () => studyMorning);
      await studio.open(tester, page, width: 390, height: 900, repository: kept);
      if (name.contains('open')) await press(tester, RegExp('^Send the materials list'));
      for (final width in [390.0, 834.0, 1440.0, 390.0]) {
        studio.resize(tester, width, 900);
        await settle(tester, 3000);
        expect(tester.takeException(), isNull, reason: 'at $width');
        // What still moves turns in its own box: nothing is laid out again.
        final sizes = _sizes(tester);
        await tester.pump(const Duration(milliseconds: 50));
        expect(_sizes(tester), sizes, reason: 'at $width');
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

List<Rect> _sizes(WidgetTester tester) => [
  for (final text in find.byType(Text).evaluate())
    if ((text.widget as Text).data case final said? when !said.contains(':')) tester.getRect(find.byWidget(text.widget).first),
];
