import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_backlit/design/theme.dart';
import 'package:stint_backlit/stint_backlit.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Backlit's own on the pages: a lamp burns behind what runs and behind
// what waits for Maya, and nowhere else.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintBacklit(launch: launch, repository: repository),
    loadFonts: backlitLoadFonts,
  );

  /// Whether a lamp burns behind the panel [words] stand on.
  bool lit(WidgetTester tester, String words) => find
      .ancestor(
        of: drawn(words).first,
        matching: find.byWidgetPredicate(
          (widget) => '${widget.runtimeType}' == '_Panel',
        ),
      )
      .evaluate()
      .any((panel) {
        BacklitSurface? surface;
        void look(Element element) {
          if (surface != null) return;
          if (element.widget case final BacklitSurface found) {
            surface = found;
          } else {
            element.visitChildren(look);
          }
        }

        panel.visitChildren(look);
        return surface!.face.lamp != null;
      });

  checkEnds(studio);
  checkFacesAtEnds(studio);
  checkOneSize(studio);
  checkPicks(studio);
  checkPanels(studio);

  for (final style in siteStyles.keys) {
    testWidgets('every page fits in $style', (tester) async {
      for (final width in [402.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks',
          'tasks&layout=list',
          'detail',
          'time',
          'report',
          'projects',
          'team',
          'project&id=guide',
          'chats',
          'chat&id=tally',
          'chat&id=new',
          'settings',
        ]) {
          await studio.open(tester, 'page=$page&preset=$style', width: width);
          fits(tester, '$page in $style at ${width.round()}');
        }
      }
    });
  }

  testWidgets('one lamp for the questions: answered, it goes to the next', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 2000);
    final first = w.questionOn(CardKind.print);
    final second = w.questionOn(CardKind.names);
    final third = w.questionOn(CardKind.entries);
    expect(
      [
        for (final one in [first, second, third]) lit(tester, one),
      ],
      [true, false, false],
    );
    await press(tester, w.askTrustFirst);
    expect(
      [
        for (final one in [second, third]) lit(tester, one),
      ],
      [true, false],
    );
    await letWork(tester);
  });

  testWidgets("the timer's lamp goes out when it is stopped", (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    expect(lit(tester, w.switchTask), isTrue);
    await press(tester, w.stopTimer);
    expect(lit(tester, w.switchTask), isFalse);
    await press(tester, w.startTimer);
    expect(lit(tester, w.switchTask), isTrue);
  });

  testWidgets('on the board only what waits is lit', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(lit(tester, 'Check the plant names'), isTrue);
    for (final other in [
      'Send the materials list',
      'Edit the walking route',
      'Print attendance sheets',
    ]) {
      expect(lit(tester, other), isFalse, reason: other);
    }
  });
}
