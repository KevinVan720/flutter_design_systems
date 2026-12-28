import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_pixel_art/design/theme.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/screen.dart';

// What is Pixel's own: everything stands on its grid, the timer and the
// companions are in the status bar on every page, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
    loadFonts: pixelLoadFonts,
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

  testWidgets('the timer stands in the status bar on every page', (
    tester,
  ) async {
    final stop = find.byWidgetPredicate(
      (widget) =>
          widget is PixelIconButton && widget.semanticLabel == w.stopTimer,
    );
    for (final width in [402.0, 834.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      final at = tester.getRect(stop);
      expect(at.top, greaterThan(874 * .7), reason: 'at ${width.round()}');
      for (final place in ['tasks', 'projects', 'time', 'chats']) {
        await studio.open(tester, 'page=$place', width: width);
        expect(tester.getRect(stop), at, reason: '$place at ${width.round()}');
      }
    }
  });

  testWidgets('a companion in the status bar opens their talk', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(words(tester), isNot(contains('Message Quill')));
    await press(tester, RegExp('^Quill, '));
    expect(words(tester), contains('Message Quill'));
  });
}
