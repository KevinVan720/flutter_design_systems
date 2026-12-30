// The thumb of a pager and of segments slides under their words, and each word turns as the thumb comes to it, so none is
// dark on the dark trough or light on the yellow thumb on the way.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parts =
      <String, (Widget Function(int, ValueChanged<int>), List<String>)>{
        'pager': (
          (at, to) =>
              ComicPagination(pageCount: 3, page: at, onPageChanged: to),
          ['1', '2', '3'],
        ),
        'segments': (
          (at, to) => ComicSegmentedButton<int>(
            semanticLabel: 'Period',
            segments: const [
              ComicButtonSegment(0, 'Day'),
              ComicButtonSegment(1, 'Week'),
              ComicButtonSegment(2, 'Month'),
            ],
            value: at,
            onChanged: to,
          ),
          ['Day', 'Week', 'Month'],
        ),
      };
  for (final MapEntry(key: name, value: (build, words)) in parts.entries) {
    testWidgets('a word of a $name turns as the thumb comes to it', (
      tester,
    ) async {
      var at = 0;
      await tester.pumpWidget(
        ComicApp(
          brightness: Brightness.dark,
          home: Center(
            child: StatefulBuilder(
              builder: (context, setState) =>
                  build(at, (to) => setState(() => at = to)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Color ink(int i) => tester
          .renderObject<RenderParagraph>(find.text(words[i]))
          .text
          .style!
          .color!;
      final (lit, plain) = (ink(0), ink(1));
      expect(lit, isNot(plain));

      await tester.tap(find.text(words[2]));
      final seen = <int>[];
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        final now = [
          for (var i = 0; i < 3; i++)
            if (ink(i) == lit) i,
        ];
        expect(now, hasLength(1), reason: 'frame $frame');
        if (seen.isEmpty || seen.last != now.single) seen.add(now.single);
      }
      expect(seen, [0, 1, 2], reason: 'it goes along with the thumb');
      expect(at, 2);
    });
  }
}
