// A side in a section header's style is a rule over the heading, as wide as its
// line, with the header's own room between it and the words. It stands outside
// what a folding header presses. With none the header is as it was.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

const _rule = BorderSide(color: Color(0xFF111111), width: 3);
const _style = MinimalStyle(side: WidgetStatePropertyAll(_rule));

Finder get _rules => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration == const BoxDecoration(border: Border(top: _rule)),
);

Future<void> _pump(
  WidgetTester tester,
  Widget header, {
  bool themed = false,
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  columnHost(
    Directionality(
      textDirection: direction,
      child: Column(mainAxisSize: MainAxisSize.min, children: [header]),
    ),
    theme: themed
        ? lightTheme.copyWith(
            components: lightTheme.components.copyWith(sectionHeader: _style),
          )
        : null,
  ),
);

void main() {
  final header = find.byType(MinimalSectionHeader), words = find.text('TODAY');

  testWidgets('the rule stands over the words, as wide as their line', (
    tester,
  ) async {
    await _pump(tester, const MinimalSectionHeader('Today'));
    expect(_rules, findsNothing);
    final plain = tester.getRect(header), word = tester.getRect(words);

    // Unmounted between the two: a host eases from one theme to the next.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, const MinimalSectionHeader('Today'), themed: true);
    final band = tester.getRect(header), rule = tester.getRect(_rules);
    expect(band.height, plain.height + _rule.width);
    expect(rule.top, band.top);
    expect(rule.height, _rule.width);
    expect(rule.left, word.left);
    expect(rule.right, band.right - MinimalSectionHeader.inset.right);
    expect(tester.getRect(words), word.translate(0, _rule.width));
  });

  testWidgets('it keeps to the insets given, right to left too', (
    tester,
  ) async {
    const inset = EdgeInsetsDirectional.fromSTEB(40, 20, 8, 4);
    for (final (direction, left, right) in [
      (TextDirection.ltr, 40.0, 8.0),
      (TextDirection.rtl, 8.0, 40.0),
    ]) {
      await _pump(
        tester,
        const MinimalSectionHeader('Today', padding: inset, style: _style),
        direction: direction,
      );
      final band = tester.getRect(header), rule = tester.getRect(_rules);
      expect(rule.left, band.left + left);
      expect(rule.right, band.right - right);
    }
  });

  testWidgets('a section hands it to its header', (tester) async {
    await _pump(
      tester,
      const MinimalSection(
        title: 'Today',
        style: _style,
        child: SizedBox(height: 20),
      ),
    );
    expect(_rules, findsOneWidget);
  });

  testWidgets('a folding header is pressed under it, its action beside', (
    tester,
  ) async {
    var folds = 0;
    await _pump(
      tester,
      MinimalSectionHeader(
        'Today',
        style: _style,
        onExpansionChanged: (_) => folds++,
        trailing: const SizedBox.square(dimension: 16),
      ),
    );
    final rule = tester.getRect(_rules), band = tester.getRect(header);
    expect(rule.right, band.right - MinimalSectionHeader.inset.right);
    await tester.tapAt(rule.center);
    expect(folds, 0);
    await tester.tap(words);
    expect(folds, 1);
  });
}
