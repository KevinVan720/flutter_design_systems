// Ledger's own figures, in a language with digits of its own.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => LedgerApp(
      currency: 'USD',
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: ledgerLoadFonts,
    parts: {
      'one-time code': () => const LedgerCodeField(labelText: 'Code'),
      'avatar stack': () => const LedgerAvatarStack(
        names: [
          'Ana Diaz',
          'Ben Lund',
          'Cleo Maas',
          'Dov Reed',
          'Eli Young',
          'Fay Brook',
        ],
        max: 3,
      ),
      'badge': () => const LedgerBadge(count: 12, child: Text('Storage')),
      'counter': () => const LedgerCounter(1284),
      'gauge': () => const LedgerGauge(ratio: .4),
      'stepper': () =>
          LedgerStepper(value: 12, labelText: 'Storage', onChanged: (_) {}),
      'pagination': () =>
          LedgerPagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'sparkline': () =>
          const LedgerSparkline(label: 'Storage', values: [1, 3, 2]),
      'heatmap': () => const LedgerHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const LedgerScatterChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
      ),
      'progress bar': () =>
          const LedgerProgressBar(label: Text('Storage'), value: .4),
      'progress ring': () => const LedgerProgressRing(
        label: Text('Storage'),
        value: .4,
        showValue: true,
      ),
      'range slider': () => LedgerRangeSlider(
        label: const Text('Storage'),
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'slider': () => LedgerSlider(
        label: const Text('Storage'),
        value: .4,
        onChanged: (_) {},
      ),
      'step progress': () => const LedgerStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
      'pie chart': () => const LedgerPieChart(
        label: Text('Storage'),
        shares: [LedgerShare('Photos', 40), LedgerShare('Music', 25)],
      ),
      'stack bar': () => const LedgerStackBar(
        semanticLabel: 'Storage',
        total: 100,
        freeLabel: 'Free',
        parts: [
          LedgerStackPart.named('Photos', 40),
          LedgerStackPart.named('Music', 25),
        ],
      ),
      'net worth chart': () => const LedgerNetWorthChart(
        values: [61.4, 62.9, 78.18],
        low: 56,
        high: 82,
        grid: [],
        endLabel: Text('Today'),
      ),
      'cumulative chart': () => LedgerCumulativeChart(
        cumulative: const [10, 40, 55],
        budget: 200,
        days: 31,
        high: 240,
        grid: const [],
        budgetLabel: const Text('Budget'),
        month: DateTime(2026, 10),
      ),
      'goal chart': () => const LedgerGoalChart(
        history: [(0, 400), (1, 900), (2, 1500)],
        months: 19,
        target: 4000,
        low: 0,
        high: 4400,
        grid: [],
        targetLabel: Text('Target'),
      ),
      'file upload': () => LedgerFileUpload(
        labelText: 'Files',
        onPick: () {},
        files: const [
          LedgerFile('notes.txt', bytes: 2400000),
          LedgerFile('song.mp', bytes: 2400000, progress: .4),
        ],
      ),
    },
  );
}
