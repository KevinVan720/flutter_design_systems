// Neumorphism's own figures, in a language with digits of its own.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => NeumorphicApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: neumorphicLoadFonts,
    parts: {
      'one-time code': () => const NeumorphicInputOtp(labelText: 'Code'),
      'number field': () => NeumorphicNumberField(value: 12, onChanged: (_) {}),
      'slider': () => NeumorphicSlider(
        value: .4,
        semanticLabel: 'Storage',
        onChanged: (_) {},
      ),
      'knob': () => NeumorphicKnob(value: .4, onChanged: (_) {}),
      'rating': () => NeumorphicRating(
        semanticLabel: 'Storage',
        value: 3,
        onChanged: (_) {},
      ),
      'step progress': () => const NeumorphicStepProgress(
        count: 5,
        currentStep: 1,
        name: Text('Storage'),
      ),
      'pagination': () =>
          NeumorphicPagination(count: 12, page: 2, onChanged: (_) {}),
      'linear progress indicator': () =>
          const NeumorphicLinearProgressIndicator(
            value: .4,
            label: Text('Storage'),
          ),
      'badge': () => const NeumorphicBadge(12),
      'pie chart': () => const NeumorphicPieChart(
        semanticLabel: 'Storage',
        slices: [
          NeumorphicPieSlice('Photos', 40),
          NeumorphicPieSlice('Music', 25),
        ],
      ),
      'sparkline': () => const NeumorphicSparkline(
        semanticLabel: 'Storage',
        values: [1, 3, 2],
      ),
      'heatmap': () => const NeumorphicHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const NeumorphicScatterChart(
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
      'line chart': () => const NeumorphicLineChart(
        semanticLabel: 'Storage',
        series: [
          NeumorphicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const NeumorphicBarChart(
        semanticLabel: 'Storage',
        series: [
          NeumorphicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const NeumorphicAreaChart(
        semanticLabel: 'Storage',
        series: [
          NeumorphicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'meter': () => const NeumorphicMeter(label: Text('Storage'), value: .4),
      'meter of parts': () => const NeumorphicMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'range slider': () => NeumorphicRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'counter': () => const NeumorphicCounter(value: 1284),
      'avatar group': () => const NeumorphicAvatarGroup([
        NeumorphicFace('AD'),
        NeumorphicFace('BL'),
        NeumorphicFace('CM'),
        NeumorphicFace('DR'),
        NeumorphicFace('EY'),
        NeumorphicFace('FB'),
      ], most: 3),
    },
  );
}
