// `formatY` writes a chart's values everywhere they are read: on the axis, in
// the readout, for a screen reader and in the table.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

String _money(double value) => '\$${value.round()}';

const _months = ['Jan', 'Feb', 'Mar'];

const _costs = [
  RawChartSeries(
    label: 'Costs',
    points: [
      RawChartPoint(0, 120),
      RawChartPoint(1, 240),
      RawChartPoint(2, 90),
    ],
  ),
];

Widget _bar(String Function(double value)? formatY) => CyberdeckBarChart(
  semanticLabel: 'Costs by month',
  series: _costs,
  categories: _months,
  formatY: formatY,
  showTableToggle: true,
);

Widget _area(String Function(double value)? formatY) => CyberdeckAreaChart(
  semanticLabel: 'Costs by month',
  series: _costs,
  categories: _months,
  formatY: formatY,
  showTableToggle: true,
);

Widget _line(String Function(double value)? formatY) => CyberdeckLineChart(
  semanticLabel: 'Costs by month',
  series: _costs,
  categories: _months,
  formatY: formatY,
  showTableToggle: true,
);

Future<void> _pump(WidgetTester tester, Widget chart) async {
  await tester.pumpWidget(
    CyberdeckApp(
      key: UniqueKey(),
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, chart) in [
    ('bar', _bar),
    ('area', _area),
    ('line', _line),
  ]) {
    testWidgets('the $name chart writes its values as the app does', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, chart(_money));

      // The axis: the room its longest value takes comes from the same words.
      final raw = tester.widget<RawChart>(find.byType(RawChart));
      expect(raw.formatY!(240), r'$240');

      // The keys read the values out.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Costs by month').first)
            .value,
        contains(r'$240'),
      );

      await tester.tap(
        find.textContaining(RegExp('data table', caseSensitive: false)),
      );
      await tester.pumpAndSettle();
      expect(find.text(r'$240'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('without one the values stay numbers', (tester) async {
    await _pump(tester, _bar(null));
    await tester.tap(
      find.textContaining(RegExp('data table', caseSensitive: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text('240'), findsOneWidget);
  });
}
