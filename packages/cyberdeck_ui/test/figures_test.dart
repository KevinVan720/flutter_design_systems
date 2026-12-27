// Cyberdeck's own figures, in a language with digits of its own.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => CyberdeckApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: cyberdeckLoadFonts,
    parts: {
      'one-time code': () => const CyberdeckOtpField(semanticLabel: 'Code'),
      'line chart': () => const CyberdeckLineChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const CyberdeckBarChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const CyberdeckAreaChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'sparkline': () =>
          const CyberdeckSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'donut chart': () => const CyberdeckDonutChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'avatar group': () => const CyberdeckAvatarGroup(
        avatars: [
          CyberdeckAvatar(initials: 'AD'),
          CyberdeckAvatar(initials: 'BL'),
          CyberdeckAvatar(initials: 'CM'),
          CyberdeckAvatar(initials: 'DR'),
          CyberdeckAvatar(initials: 'EY'),
          CyberdeckAvatar(initials: 'FB'),
        ],
        overflowCount: 3,
      ),
      'badge': () => const CyberdeckBadge(count: 12),
      'counter': () => const CyberdeckCounter(value: 1284),
      'gauge': () => const CyberdeckGauge(value: .4),
      'heatmap': () => const CyberdeckHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'number field': () => CyberdeckNumberField(value: 12, onChanged: (_) {}),
      'slider': () => CyberdeckSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'progress bar': () =>
          const CyberdeckProgressBar(value: .4, semanticLabel: 'Storage'),
      'range slider': () => CyberdeckRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => CyberdeckRating(value: 3, onChanged: (_) {}),
      'meter': () => const CyberdeckMeter(value: .4),
      'meter of parts': () => const CyberdeckMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'pagination': () =>
          CyberdeckPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const CyberdeckStepProgress(
        steps: [
          CyberdeckStep(label: Text('Plan')),
          CyberdeckStep(label: Text('Build')),
          CyberdeckStep(label: Text('Ship')),
        ],
        currentStep: 1,
      ),
    },
  );
}
