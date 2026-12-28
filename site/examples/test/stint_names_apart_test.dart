// The old and the new name of a plant stand apart on a desktop, in every look: where
// a look set no room between the columns, "Polygonum amphibium" ran into
// "Persicaria amphibia".
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/studio/names_rows.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// The words of [box] and where each is drawn, with the name it is of.
List<(String, Rect)> _words(RenderObject box) {
  final words = <(String, Rect)>[];
  void look(RenderObject part) {
    if (part is RenderParagraph) {
      final text = part.text.toPlainText();
      for (final word in RegExp(r'\S+').allMatches(text)) {
        final drawn = part.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        for (final piece in drawn) {
          words.add((
            text,
            MatrixUtils.transformRect(
              part.getTransformTo(null),
              piece.toRect(),
            ),
          ));
        }
      }
    }
    part.visitChildren(look);
  }

  look(box);
  return words;
}

void main() {
  for (final look in looks) {
    testWidgets('$look: the names in a row stand apart', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var seen = 0;
      for (final language in ['en', 'es', 'ar']) {
        for (final width in [1024.0, 1100.0, 1200.0, 1280.0, 1360.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 2400);
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch.fromUri(
                Uri.parse('https://stint.example/?page=today&lang=$language'),
              ),
            ),
          );
          await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          for (final rows in find.byType(NamesRows).evaluate()) {
            final words = _words(rows.renderObject!);
            seen += words.length;
            for (final (i, (one, at)) in words.indexed) {
              for (final (other, there) in words.skip(i + 1)) {
                // Of one name, or on another line.
                if (one == other ||
                    (at.center.dy - there.center.dy).abs() >
                        math.min(at.height, there.height) / 2) {
                  continue;
                }
                final apart = at.left < there.left
                    ? there.left - at.right
                    : at.left - there.right;
                expect(
                  apart,
                  greaterThanOrEqualTo(7.5),
                  reason: '"$one" and "$other" at $width in $language',
                );
              }
            }
          }
          // What else the page may do wrong is told by the other tests.
          tester.takeException();
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      // Civic asks one question at a time, and opens the names on their own.
      expect(seen, look == 'civic' ? 0 : greaterThan(0));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
