import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_sketch/design/theme.dart';
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Sketch's own: an agent writes in pencil, in dashes, until somebody goes
// over it; and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintSketch(launch: launch, repository: repository),
    loadFonts: sketchLoadFonts,
  );

  for (final style in siteStyles.keys) {
    testWidgets('every page fits in $style', (tester) async {
      for (final width in [402.0, 834.0, 1440.0]) {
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

  testWidgets('what an agent suggests is in dashes until it is kept', (
    tester,
  ) async {
    // The dashes round the card with the plant names, if it has any.
    Finder dashes() => find.ancestor(
      of: find.text('Lesser celandine'),
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is SketchDashedBox,
      ),
    );
    await studio.open(
      tester,
      'page=project&id=guide',
      width: 1440,
      height: 2400,
    );
    expect(dashes(), findsOneWidget);
    await press(tester, w.keep);
    expect(dashes(), findsNothing);
    await press(tester, w.undo);
    expect(dashes(), findsOneWidget);
  });

  checkEnds(studio);
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
}
