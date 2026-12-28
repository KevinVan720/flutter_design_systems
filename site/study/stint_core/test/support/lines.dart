import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';
import 'words_on.dart';

// Where a line may end: at a space, after a hyphen or a stroke.
final _piece = RegExp(r'[^\s\-–—/·…]+');

// How far [words] run past the end of what they are drawn in, without dots: their
// own line, or what cuts off what is in it. A list one pulls along cuts nothing.
double _cut(RenderParagraph words) {
  final one = words.maxLines == 1 || !words.softWrap;
  final wide = words.getMaxIntrinsicWidth(double.infinity);
  if (one &&
      words.overflow != TextOverflow.ellipsis &&
      wide > words.size.width) {
    return wide - words.size.width;
  }
  final box = MatrixUtils.transformRect(
    words.getTransformTo(null),
    Offset.zero & words.size,
  );
  RenderObject child = words;
  for (
    var parent = words.parent;
    parent != null && parent is! RenderAbstractViewport;
    child = parent, parent = parent.parent
  ) {
    final clip = parent.describeApproximatePaintClip(child);
    if (clip == null) continue;
    final seen = MatrixUtils.transformRect(parent.getTransformTo(null), clip);
    if (!seen.overlaps(box)) return 0;
    if (box.right > seen.right + 1) return box.right - seen.right;
    if (box.left < seen.left - 1) return seen.left - box.left;
  }
  return 0;
}

/// What is wrong with the lines on the page now: one that ends inside a word, words
/// that are cut off, and a name in its head that is cut short.
///
/// On a phone every word in the head counts; on a wider page only its name, since a
/// list beside it may shorten what it holds.
Iterable<String> lineFaults(WidgetTester tester, {required bool phone}) sync* {
  final seen = <RenderObject>{};
  for (final MapEntry(key: said, value: things) in wordsOn(
    tester,
    all: true,
  ).entries) {
    for (final (place, element, list) in things) {
      final words = element.renderObject;
      if (words is! RenderParagraph || !seen.add(words)) continue;
      final text = words.text.toPlainText();
      for (final word in _piece.allMatches(text)) {
        final boxes = words.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        // A count in smaller figures stands on the same line.
        if (boxes.any((box) => box.top > boxes.first.bottom - 2)) {
          yield 'a line ends inside "${word[0]}" of "$said"';
        }
      }
      if (_cut(words) case final by when by > 1) {
        yield '"$said" is cut off by ${by.toStringAsFixed(1)}';
      }
      if (list == null &&
          place.top < 160 &&
          (phone || (words.text.style?.fontSize ?? 0) >= 17) &&
          words.didExceedMaxLines) {
        yield '"$said" is cut short in the head';
      }
    }
  }
}

/// A small phone, 360 wide, and a small laptop or a tablet on its side, 1024 wide:
/// no line ends inside a word, no head is cut short, and the places at the foot
/// stand in one row, each on one line.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkLines(StudioTester studio, {Map<String, String> unless = const {}}) {
  for (final (width, height) in [(360.0, 740.0), (1024.0, 768.0)]) {
    for (final language in [StintLanguage.en, StintLanguage.es]) {
      testWidgets('no line ends inside a word at ${width.round()}, '
          '${language.name}', (tester) async {
        final w = StintWords(language), faults = <String>{};
        void look(String page) {
          for (final fault in lineFaults(tester, phone: width < 600)) {
            final whole = '$page: $fault';
            if (!unless.keys.any(whole.contains)) faults.add(whole);
          }
        }

        for (final page in [
          'today',
          'tasks',
          'tasks&layout=list',
          'detail',
          'comments',
          'projects',
          'team',
          'chats',
          'chat&id=quill',
          'chat&id=tally',
          'chat&id=pin',
          'time',
          'report',
          'settings',
        ]) {
          await studio.open(
            tester,
            'page=$page&lang=${language.name}',
            width: width,
            height: height,
          );
          look(page);
          if (page == 'today' && width < 600) {
            final names = [for (final place in Place.tabs) w.nameOf(place)];
            final places = [
              for (final words
                  in tester.allRenderObjects.whereType<RenderParagraph>())
                if (words.attached && words.hasSize)
                  if ((
                        words.text.toPlainText().toLowerCase(),
                        words.localToGlobal(Offset.zero) & words.size,
                      )
                      case (final said, final at)
                      when at.top > height - 120 &&
                          names.any((name) => said == name.toLowerCase()))
                    (said, at),
            ];
            // The key held down in a bar of keys stands a little lower.
            final middles = [for (final (_, at) in places) at.center.dy]
              ..sort();
            var rows = 1;
            for (var i = 1; i < middles.length; i++) {
              if (middles[i] - middles[i - 1] > places.first.$2.height / 2) {
                rows++;
              }
            }
            if (rows > 1) faults.add('the places stand in $rows rows');
          }
        }
        for (final view in RoomView.values) {
          await studio.open(
            tester,
            'page=today&lang=${language.name}',
            width: width,
            height: height,
          );
          tester
                .widget<StudioScope>(find.byType(StudioScope).first)
                .host
                .currentState!
            ..roomViews['guide'] = view
            ..openRoom('guide');
          await settle(tester);
          look('a project, ${view.name}');
        }
        expect(faults, isEmpty, reason: faults.join('\n'));
      }, variant: deviceAt(width));
    }
  }
}
