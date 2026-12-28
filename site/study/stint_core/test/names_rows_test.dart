// Three names stand in columns while each word has its room there, just as a row
// of three shares sets them, and else under each other, as a column with a wrap
// sets those.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/studio/names_rows.dart';

const _lines = [
  ('Lesser celandine', 'Ranunculus ficaria', 'Ficaria verna'),
  (
    'Rosebay willowherb',
    'Epilobium angustifolium',
    'Chamaenerion angustifolium',
  ),
  ('Amphibious bistort', 'Polygonum amphibium', 'Persicaria amphibia'),
];

const _style = TextStyle(fontSize: 10, height: 1.4);
const _small = TextStyle(fontSize: 8, height: 1.5);

final _rule = Container(height: 1, color: const Color(0xFF888888));

Widget _rows({required bool ruled}) => NamesRows(
  gap: 12,
  underSpacing: 2,
  beside: 10,
  between: 9,
  rule: ruled ? _rule : null,
  lines: [
    for (final (name, second, third) in _lines)
      (
        Text(name, style: _style),
        Text(second, style: _small),
        Text(third, style: _small),
      ),
  ],
);

// The same out of a row, or a column and a wrap.
Widget _plain({required bool ruled, required bool columns}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final (i, (name, second, third)) in _lines.indexed) ...[
      if (i > 0 && ruled) _rule,
      Padding(
        padding: EdgeInsets.only(
          top: i == 0 ? 0 : 9,
          bottom: i == _lines.length - 1 ? 0 : 9,
        ),
        child: columns
            ? Row(
                spacing: 12,
                children: [
                  Expanded(flex: 4, child: Text(name, style: _style)),
                  Expanded(flex: 5, child: Text(second, style: _small)),
                  Expanded(flex: 5, child: Text(third, style: _small)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(name, style: _style),
                  Wrap(
                    spacing: 10,
                    children: [
                      Text(second, style: _small),
                      Text(third, style: _small),
                    ],
                  ),
                ],
              ),
      ),
    ],
  ],
);

void main() {
  for (final direction in TextDirection.values) {
    for (final ruled in [true, false]) {
      testWidgets('three names, ${direction.name}, '
          '${ruled ? 'ruled' : 'without a rule'}', (tester) async {
        tester.view
          ..physicalSize = const Size(900, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        Future<Map<String, Rect>> places(Widget rows, double width) async {
          await tester.pumpWidget(
            Directionality(
              textDirection: direction,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      rows,
                      const Text('Under it', style: _style),
                    ],
                  ),
                ),
              ),
            ),
          );
          return {
            for (final (name, second, third) in _lines)
              for (final words in [name, second, third, 'Under it'])
                words: tester.getRect(find.text(words)),
          };
        }

        // The test's letters are squares: "angustifolium" is 104 wide, and has
        // its room in a share of 5 from 316 on, "willowherb" its 100 in one of 4
        // from 374 on.
        for (final (width, columns) in [
          (240.0, false),
          (330.0, false),
          (373.0, false),
          (374.0, true),
          (420.0, true),
          (880.0, true),
        ]) {
          final set = await places(_rows(ruled: ruled), width);
          final plain = await places(
            _plain(ruled: ruled, columns: columns),
            width,
          );
          for (final MapEntry(key: words, value: place) in plain.entries) {
            expect(
              set[words],
              rectMoreOrLessEquals(place, epsilon: .001),
              reason: '"$words" at $width',
            );
          }
        }
      });
    }
  }

  testWidgets('a hugging bubble asks how wide and high they are', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: IntrinsicHeight(
            child: IntrinsicWidth(child: _rows(ruled: false)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final tops = {
      for (final words in ['Lesser celandine', 'Ficaria verna'])
        tester.getCenter(find.text(words)).dy,
    };
    expect(tops, hasLength(1));
  });
}
