// The week's report from the narrowest phone to a wide window, in every language:
// no figure breaks over two lines or is cut off, and none lies out of sight. In
// five looks the table scrolled sideways under 680 wide, with the total out of
// sight and nothing that said so; in twelve its figures stood on two lines.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/src/studio/report.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// The faces an app draws in where a look brings none of its own.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final family in const [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    final loader = FontLoader(family);
    for (final face in const ['Regular', 'Medium', 'Bold']) {
      final bytes = File(
        '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
      ).readAsBytesSync();
      loader.addFont(Future.value(bytes.buffer.asByteData()));
    }
    await loader.load();
  }
}

/// [text] without its digits, its sign and the marks of its direction.
String _units(String text) => text.replaceAll(
  RegExp(r'[\d\u{660}-\u{669}+−\u{2066}\u{2069}]', unicode: true),
  '',
);

/// The hours and minutes on the report, "15h 45m", that have less room than they
/// need: they break or are cut off.
Iterable<String> _squeezed(
  WidgetTester tester,
  Finder report,
  StintLanguage language,
) sync* {
  final words = StintWords(language);
  final units = {
    for (final m in [75, 60, 15]) _units(words.duration(m)),
  };
  for (final box in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: report, matching: find.byType(RichText)),
  )) {
    final text = box.text.toPlainText();
    if (!units.contains(_units(text))) continue;
    if (box.getMaxIntrinsicWidth(double.infinity) > box.size.width + .5) {
      yield text;
    }
  }
}

void main() {
  setUpAll(_loadRoboto);
  for (final look in looks) {
    testWidgets('$look: the report has its whole width in sight', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final hidden = <String>[];
      for (final language in StintLanguage.values) {
        tester.view.physicalSize = const Size(360, 2400);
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
        for (var width = 360; width <= 1600; width += width < 1040 ? 20 : 80) {
          tester.view.physicalSize = Size(width.toDouble(), 2400);
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 600));
          final report = find.byType(WeekReport);
          expect(report, findsOneWidget, reason: 'at $width');
          final squeezed = _squeezed(tester, report, language);
          if (squeezed.isNotEmpty) {
            hidden.add(
              '${language.name}, $width: squeezed: ${squeezed.join(', ')}',
            );
          }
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
