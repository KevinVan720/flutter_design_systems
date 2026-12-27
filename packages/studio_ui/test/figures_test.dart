// Studio's own figures, in a language with digits of its own.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => StudioApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: studioLoadFonts,
    parts: {
      'one-time code': () => const StudioCodeField(labelText: 'Code'),
      'line chart': () => const StudioLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          StudioSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const StudioAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          StudioSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const StudioBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          StudioSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'pie chart': () => const StudioPieChart(
        slices: [StudioSlice('Photos', 40), StudioSlice('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'counter': () => const StudioCounter(value: 1284),
      'gauge': () => const StudioGauge(value: .4),
      'heatmap': () => const StudioHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const StudioScatterChart(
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
      'fader': () => StudioFader(value: .4, onChanged: (_) {}),
      'knob': () => StudioKnob(value: .4, onChanged: (_) {}),
      'meter': () => const StudioMeter(level: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const StudioMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'avatar group': () => const StudioAvatarGroup(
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
      'badge': () => const StudioBadge(count: 12, child: Text('Mail')),
      'stepper': () => StudioStepper(value: 12, onChanged: (_) {}),
      'progress bar': () =>
          const StudioProgressBar(value: .4, semanticLabel: 'Storage'),
      'lamp ring': () => const StudioLampRing(lit: .4),
      'range fader': () => StudioRangeFader(
        values: const StudioRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => StudioRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          StudioPagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'step progress': () => const StudioStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
    },
  );
}
