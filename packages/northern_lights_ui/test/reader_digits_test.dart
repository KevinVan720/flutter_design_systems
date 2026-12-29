// Northern Lights' own figures, in a language with digits of its own.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => AuroraApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: () async {
      final font = await File('assets/fonts/AlbertSans.ttf').readAsBytes();
      await (FontLoader(
        'packages/northern_lights_ui/Albert Sans',
      )..addFont(Future.value(ByteData.sublistView(font)))).load();
    },
    parts: {
      'one-time code': () => const AuroraOtpField(labelText: 'Code'),
      'avatar group': () => const AuroraAvatarGroup(
        max: 3,
        children: [
          AuroraAvatar(initials: 'AD'),
          AuroraAvatar(initials: 'BL'),
          AuroraAvatar(initials: 'CM'),
          AuroraAvatar(initials: 'DR'),
          AuroraAvatar(initials: 'EY'),
          AuroraAvatar(initials: 'FB'),
        ],
      ),
      'line chart': () => const AuroraLineChart(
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
      'area chart': () => const AuroraAreaChart(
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
      'bar chart': () => const AuroraBarChart(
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
      'scatter chart': () => const AuroraScatterChart(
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
      'counter': () => const AuroraCounter(value: 1284),
      'donut chart': () => const AuroraDonutChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const AuroraGauge(value: .4),
      'heatmap': () => const AuroraHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'meter': () => const AuroraMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const AuroraMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => AuroraNumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          AuroraPagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'range slider': () => AuroraRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => AuroraRating(value: 3, onChanged: (_) {}),
      'slider': () =>
          AuroraSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'step progress': () => const AuroraStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
