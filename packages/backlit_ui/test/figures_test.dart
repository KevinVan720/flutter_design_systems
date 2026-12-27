// Backlit's own figures, in a language with digits of its own.
import 'dart:io';

import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => BacklitApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: () async {
      final font = await File('assets/fonts/HankenGrotesk.ttf').readAsBytes();
      await (FontLoader(
        'packages/backlit_ui/Hanken Grotesk',
      )..addFont(Future.value(ByteData.sublistView(font)))).load();
    },
    parts: {
      'one-time code': () => const BacklitOtpField(labelText: 'Code'),
      'avatar group': () => const BacklitAvatarGroup(
        max: 3,
        children: [
          BacklitAvatar(initials: 'AD'),
          BacklitAvatar(initials: 'BL'),
          BacklitAvatar(initials: 'CM'),
          BacklitAvatar(initials: 'DR'),
          BacklitAvatar(initials: 'EY'),
          BacklitAvatar(initials: 'FB'),
        ],
      ),
      'line chart': () => const BacklitLineChart(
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
      'area chart': () => const BacklitAreaChart(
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
      'bar chart': () => const BacklitBarChart(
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
      'scatter chart': () => const BacklitScatterChart(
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
      'counter': () => const BacklitCounter(value: 1284),
      'donut chart': () => const BacklitDonutChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const BacklitGauge(value: .4),
      'heatmap': () => const BacklitHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'meter': () => const BacklitMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const BacklitMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => BacklitNumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          BacklitPagination(page: 2, count: 12, onChanged: (_) {}),
      'range slider': () => BacklitRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => BacklitRating(value: 3, onChanged: (_) {}),
      'slider': () =>
          BacklitSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'step progress': () => const BacklitStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        current: 1,
      ),
    },
  );
}
