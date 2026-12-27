import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  Widget chart({
    bool showValues = true,
    String suffix = '',
    bool horizontal = false,
  }) => AntBarChart(
    semanticLabel: 'Hours',
    showValues: showValues,
    horizontal: horizontal,
    categories: const ['Mon', 'Tue', 'Wed'],
    valueFormat: AntChartValueFormat(suffix: suffix),
    series: const [
      AntChartSeries(
        label: 'Hours',
        points: [
          AntChartPoint(0, 6),
          AntChartPoint(1, 7.5),
          AntChartPoint(2, 0),
        ],
      ),
    ],
  );

  final values = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        '${widget.painter.runtimeType}' == '_ValuesPainter',
  );

  testWidgets('a bar has its amount over it where that is asked for', (
    tester,
  ) async {
    await show(tester, chart(showValues: false));
    await tester.pumpAndSettle();
    expect(values, findsNothing);
    for (final horizontal in [false, true]) {
      await show(tester, chart(horizontal: horizontal));
      await tester.pumpAndSettle();
      // One without an amount says none.
      expect(values, paintsExactlyCountTimes(#drawParagraph, 2));
    }
  });

  testWidgets('without the room over a column none has it', (tester) async {
    await show(tester, chart(suffix: ' hours of work'));
    await tester.pumpAndSettle();
    expect(values, paintsExactlyCountTimes(#drawParagraph, 0));
  });
}
