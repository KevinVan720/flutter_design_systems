// A count after a segment's word: beside the word at any text size and in both
// directions, silent, and no reason for the segment to be higher.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Show { open, done }

void main() {
  setUpAll(carbonLoadFonts);

  for (final (name, build) in <(String, Widget Function(bool))>[
    (
      'segments',
      (counted) => CarbonSegmentedButton<_Show>(
        segments: _segments(counted),
        selected: const {_Show.open},
        onSelectionChanged: (_) {},
      ),
    ),
    (
      'tabs',
      (counted) => CarbonTabBar<_Show>(
        tabs: _segments(counted),
        value: _Show.open,
        onChanged: (_) {},
      ),
    ),
  ]) {
    for (final scale in [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('$name at ${(scale * 100).round()} %, ${direction.name}', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          Future<Size> pump({required bool counted}) async {
            await tester.pumpWidget(
              CarbonApp(
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: Directionality(
                      textDirection: direction,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: KeyedSubtree(
                          key: const ValueKey('control'),
                          child: build(counted),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            return tester.getSize(find.byKey(const ValueKey('control')));
          }

          final plain = await pump(counted: false);
          final counted = await pump(counted: true);
          expect(counted.height, moreOrLessEquals(plain.height, epsilon: 0.01));

          final word = tester.getRect(find.text('Open'));
          final badge = tester.getRect(find.byType(CarbonBadge));
          expect(badge.center.dy, moreOrLessEquals(word.center.dy, epsilon: 4));
          expect(
            direction == TextDirection.ltr
                ? badge.left - word.right
                : word.left - badge.right,
            inInclusiveRange(3, 14),
          );

          expect(
            find.bySemanticsLabel(RegExp('^Open, 4 tasks')),
            findsOneWidget,
          );
          expect(find.bySemanticsLabel('4'), findsNothing);
          semantics.dispose();
        });
      }
    }
  }
}

List<CarbonSegment<_Show>> _segments(bool counted) => [
  CarbonSegment(
    value: _Show.open,
    label: 'Open',
    badge: counted ? const CarbonBadge(count: 4) : null,
    semanticLabel: 'Open, 4 tasks',
  ),
  const CarbonSegment(value: _Show.done, label: 'Done'),
];
