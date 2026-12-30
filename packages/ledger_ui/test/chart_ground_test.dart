// Whatever a chart cuts free of its lines and slices shows what the chart stands on, also on a colour of the app's own,
// where it was the page's colour before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

const _panel = Color(0xFF1E4D3A);

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour, after a tap on it if [tap].
Future<int> _inPageColour(
  WidgetTester tester,
  Widget chart, {
  bool tap = false,
}) async {
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.ledgerTheme.background,
            child: Center(
              child: ColoredBox(
                key: const ValueKey('panel'),
                color: _panel,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(width: 340, child: chart),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final panel = tester.getRect(find.byKey(const ValueKey('panel')));
  // Not by way of a layer: a phone's browser draws one in passes of its own.
  expect(
    find.byKey(const ValueKey('panel')),
    isNot(paints..something((method, _) => method == #saveLayer)),
  );
  if (tap) {
    final finger = await tester.startGesture(
      panel.topLeft + Offset(panel.width * 0.6, panel.height * 0.45),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await finger.up();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  final image = (await tester.runAsync(
    () => tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('all')))
        .toImage(pixelRatio: 3),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final wide = image.width;
  image.dispose();
  int at(int x, int y) => bytes.getUint32((y * wide + x) * 4);
  final page = at(1, 1);
  var seen = 0;
  for (var y = (panel.top * 3).ceil(); y < (panel.bottom * 3).floor(); y++) {
    for (var x = (panel.left * 3).ceil(); x < (panel.right * 3).floor(); x++) {
      if (at(x, y) == page) seen++;
    }
  }
  return seen;
}

void main() {
  testWidgets("a gauge's pace stands clear of the hatching", (tester) async {
    expect(
      await _inPageColour(
        tester,
        const LedgerGauge(ratio: .7, pace: .5, semanticLabel: 'Food'),
      ),
      0,
    );
  });

  testWidgets('a line and its words are cut free of the hatching', (
    tester,
  ) async {
    expect(
      await _inPageColour(
        tester,
        LedgerMonthLine(
          values: const [90, 90, 100, 94, 106],
          start: 90,
          days: 31,
          low: 80,
          high: 120,
          grid: const [LedgerGridLine(90, '90'), LedgerGridLine(110, '110')],
          month: DateTime(2025),
          semanticLabel: 'Balance',
          style: LedgerStyle.from(backgroundColor: _panel),
        ),
        tap: true,
      ),
      0,
    );
  });

  testWidgets('a sum over a month is cut free of its budget', (tester) async {
    expect(
      await _inPageColour(
        tester,
        LedgerCumulativeChart(
          cumulative: const [12, 34, 55, 80],
          budget: 120,
          budgetLabel: const Text('Budget 120'),
          days: 31,
          high: 150,
          grid: const [LedgerGridLine(60, '60'), LedgerGridLine(120, '120')],
          month: DateTime(2025),
          semanticLabel: 'Spending',
          style: LedgerStyle.from(backgroundColor: _panel),
        ),
        tap: true,
      ),
      0,
    );
  });

  testWidgets('the slices are parted down to the ground', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const LedgerPieChart(
          shares: [
            LedgerShare('Supplies', 50),
            LedgerShare('Travel', 30),
            LedgerShare('Fees', 20),
          ],
          label: Text('Budget'),
        ),
      ),
      0,
    );
  });
}
