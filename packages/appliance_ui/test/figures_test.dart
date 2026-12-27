// Appliance's own figures, in a language with digits of its own.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => ApplianceApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: applianceLoadFonts,
    parts: {
      'one-time code': () => const ApplianceOtpField(semanticLabel: 'Code'),
      'line chart': () => const ApplianceLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          ApplianceChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const ApplianceAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          ApplianceChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const ApplianceBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          ApplianceChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const ApplianceDonutChart(
        slices: [('Photos', 40), ('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'stepper': () => ApplianceStepper(value: 12, onChanged: (_) {}),
      'counter': () => const ApplianceCounter(value: 1284),
      'avatar group': () => const ApplianceAvatarGroup(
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
      'progress bar': () =>
          const ApplianceProgressBar(value: .4, semanticLabel: 'Storage'),
      'progress ring': () =>
          const ApplianceProgressRing(value: .4, semanticLabel: 'Storage'),
      'meter': () => const ApplianceMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const ApplianceMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'gauge': () => const ApplianceGauge(value: .4),
      'heatmap': () => const ApplianceHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'slider': () => ApplianceSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'range slider': () => ApplianceRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => ApplianceRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          AppliancePagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'step progress': () => const ApplianceStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        current: 1,
      ),
    },
  );
}
