// WeUI's own figures, in a language with digits of its own.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/figures.dart';

import 'every_part.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => WeApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: weLoadFonts,
    parts: {
      'one-time code': () => const WeOtpField(labelText: 'Code'),
      for (final part in const [
        'pagination',
        'page dots',
        'steps',
        'number field',
        'rating',
        'slider',
        'range slider',
        'calendar',
        'range calendar',
        'typed day',
        'time field',
        'ruler',
        'dial',
        'column chart',
        'sound',
        'board',
        'meter of parts',
      ])
        part: everyPart[part]!,
      'line chart': () => const WeLineChart(
        semanticLabel: 'Storage',
        series: [
          WeChartSeries(
            label: 'Photos',
            points: [
              WeChartPoint(0, 1),
              WeChartPoint(1, 3),
              WeChartPoint(2, 2),
            ],
          ),
        ],
      ),
      'area chart': () => const WeAreaChart(
        semanticLabel: 'Storage',
        series: [
          WeChartSeries(
            label: 'Photos',
            points: [
              WeChartPoint(0, 1),
              WeChartPoint(1, 3),
              WeChartPoint(2, 2),
            ],
          ),
        ],
      ),
      'gauge': () => const WeGauge(value: .4, semanticLabel: 'Storage'),
      'meter': () => const WeMeter(value: .4, semanticLabel: 'Storage'),
      'heatmap': () => const WeHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const WeDonutChart(
        semanticLabel: 'Storage',
        slices: [
          WePieSlice(label: 'Photos', value: 40),
          WePieSlice(label: 'Music', value: 25),
        ],
      ),
      'avatar group': () => const WeAvatarGroup(
        max: 2,
        children: [
          WeAvatar(initials: 'AD'),
          WeAvatar(initials: 'BL'),
          WeAvatar(initials: 'CM'),
          WeAvatar(initials: 'DR'),
        ],
      ),
      'counter': () => const WeCounter(value: 1284),
      'image viewer': () => const _Viewer(),
    },
  );
}

// The image viewer, opened as soon as the page is there: it says which of the
// pictures it shows.
class _Viewer extends StatefulWidget {
  const _Viewer();

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  static Widget _picture(BuildContext context) =>
      const ColoredBox(color: Color(0xFFB05A3C));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showWeImageViewer(
        context,
        images: const [
          RawViewerImage.builder(
            _picture,
            size: Size(1200, 800),
            title: 'The old studio',
          ),
          RawViewerImage.builder(
            _picture,
            size: Size(1200, 800),
            title: 'The new studio',
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 40);
}
