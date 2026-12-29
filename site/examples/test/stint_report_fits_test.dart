// The week's report in a narrow window: its table stands whole or gives way to
// the list a phone has. In five looks it scrolled sideways under 680 wide, with
// the total out of sight and nothing that said so.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/src/studio/report.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

void main() {
  for (final look in looks) {
    testWidgets('$look: the report has its whole width in sight', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final hidden = <String>[];
      for (final language in [
        StintLanguage.en,
        StintLanguage.es,
        StintLanguage.ar,
      ]) {
        tester.view.physicalSize = const Size(600, 2400);
        final app = await tester.runAsync(
          () => studies.openStudy(
            look,
            StintLaunch(
              language: language,
              place: Place.time,
              timeView: TimeView.report,
            ),
          ),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        for (var width = 600; width <= 1040; width += 20) {
          tester.view.physicalSize = Size(width.toDouble(), 2400);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          final report = find.byType(WeekReport);
          expect(report, findsOneWidget, reason: 'at $width');
          for (final scroll in tester.stateList<ScrollableState>(
            find.descendant(of: report, matching: find.byType(Scrollable)),
          )) {
            final at = scroll.position;
            if (at.axis == Axis.horizontal && at.maxScrollExtent > .5) {
              hidden.add(
                '${language.name}, $width: '
                '${at.maxScrollExtent.toStringAsFixed(1)} out of sight',
              );
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(hidden, isEmpty, reason: hidden.join('\n'));
    });
  }
}
