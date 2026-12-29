// The figures Spectrum's parts write themselves, in a language with digits of
// its own.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => SpectrumApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: spectrumLoadFonts,
    parts: {
      'one-time code': () => const SpectrumOtpField(labelText: 'Code'),
      'avatar group': () => const SpectrumAvatarGroup(
        max: 3,
        children: [
          SpectrumAvatar(initials: 'AD'),
          SpectrumAvatar(initials: 'BL'),
          SpectrumAvatar(initials: 'CM'),
          SpectrumAvatar(initials: 'DR'),
          SpectrumAvatar(initials: 'EY'),
          SpectrumAvatar(initials: 'FB'),
        ],
      ),
      'line chart': () => const SpectrumLineChart(
        series: [
          SpectrumChartSeries(
            label: 'Photos',
            points: [
              SpectrumChartPoint(0, 1),
              SpectrumChartPoint(1, 3),
              SpectrumChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const SpectrumAreaChart(
        series: [
          SpectrumChartSeries(
            label: 'Photos',
            points: [
              SpectrumChartPoint(0, 1),
              SpectrumChartPoint(1, 3),
              SpectrumChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const SpectrumBarChart(
        series: [
          SpectrumChartSeries(
            label: 'Photos',
            points: [
              SpectrumChartPoint(0, 1),
              SpectrumChartPoint(1, 3),
              SpectrumChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'scatter chart': () => const SpectrumScatterChart(
        series: [
          SpectrumChartSeries(
            label: 'Photos',
            points: [
              SpectrumChartPoint(0, 1),
              SpectrumChartPoint(1, 3),
              SpectrumChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
      ),
      'counter': () => const SpectrumCounter(value: 1284),
      'donut chart': () => const SpectrumDonutChart(
        slices: [
          SpectrumPieSlice(label: 'Photos', value: 40),
          SpectrumPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const SpectrumGauge(value: .4),
      'heatmap': () => const SpectrumHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'meter': () => const SpectrumMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const SpectrumMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => SpectrumNumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          SpectrumPagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'range slider': () => SpectrumRangeSlider(
        values: const SpectrumRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => SpectrumRating(value: 3, onChanged: (_) {}),
      'slider': () => SpectrumSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'calendar': () => SpectrumCalendar(
        selectedDate: DateTime(2026, 6, 18),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onDateChanged: (_) {},
      ),
      'date field': () =>
          SpectrumDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => SpectrumDatePicker(
        value: DateTime(2026, 6, 18, 9, 15),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        showTime: true,
        onChanged: (_) {},
      ),
      'progress bar': () =>
          const SpectrumProgressBar(value: .4, labelText: 'Storage'),
      'step progress': () => const SpectrumStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
