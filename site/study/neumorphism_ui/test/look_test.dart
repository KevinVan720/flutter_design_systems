import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_neumorphism/design/theme.dart';
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Neumorphism's own on the pages: the relief says how the work stands,
// in every style the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
    loadFonts: neumorphicLoadFonts,
  );

  /// The surface under [words] that is as wide as a card, if there is one.
  NeumorphicSurfaceLevel? under(WidgetTester tester, String words) => find
      .ancestor(
        of: drawn(words).first,
        matching: find.byWidgetPredicate(
          (widget) => widget is NeumorphicSurface && !widget.round,
        ),
      )
      .evaluate()
      .map((element) => (element.widget as NeumorphicSurface).cast)
      .firstOrNull;

  checkEnds(studio);
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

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

  testWidgets('on the board work stands out and a question is a hollow', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(under(tester, 'Send the materials list'), isNull);
    expect(
      under(tester, 'Edit the walking route'),
      NeumorphicSurfaceLevel.slab,
    );
    expect(under(tester, 'Check the plant names'), NeumorphicSurfaceLevel.well);
    expect(under(tester, 'Print attendance sheets'), isNull);
  });

  testWidgets('a card is a hollow until its question is answered', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=tally', width: 1440);
    const line = 'Call with the Trust';
    expect(under(tester, line), NeumorphicSurfaceLevel.well);
    await press(tester, w.saveBoth);
    expect(under(tester, line), NeumorphicSurfaceLevel.slab);
  });

  testWidgets('the timer sinks back when it is stopped', (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    double relief() {
      final style = tester
          .widget<NeumorphicMiniDial>(find.byType(NeumorphicMiniDial))
          .style!;
      return (style.slots[NeumorphicReliefStyle.slot]?.resolve(
            {},
          ) as NeumorphicReliefStyle?)?.intensity ??
          1;
    }

    expect(relief(), 1);
    await press(tester, w.stopTimer);
    expect(relief(), lessThan(.5));
    await press(tester, w.startTimer);
    expect(relief(), 1);
  });
}
