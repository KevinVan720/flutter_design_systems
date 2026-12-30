// No chart casts a shadow the web's engine blurs in passes of its own, at rest, with a
// mark picked and with the keyboard on it; nor do people, a swatch and a house.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/chart.dart'
    show NeumorphicChart, NeumorphicChartKind;
import 'package:ui_core_test/ui_core_test.dart';

import 'palettes.dart';

const _check = DesignBlurCheck(label: 'Neumorphism', mostOnWeb: 0);

Map<String, Widget> _parts() => {
  'bars': const NeumorphicChart(
    semanticLabel: 'Hours',
    kind: NeumorphicChartKind.bar,
    height: 140,
    labels: ['Mon', 'Tue', 'Wed', 'Thu'],
    series: [
      NeumorphicChartSeries('Desk', [6, 7.5, 4, 8]),
      NeumorphicChartSeries('Site', [2, 1, 4, .2]),
    ],
  ),
  'line': const NeumorphicChart(
    semanticLabel: 'Visits',
    height: 140,
    labels: ['Mon', 'Tue', 'Wed', 'Thu'],
    series: [
      NeumorphicChartSeries('This week', [6, 7.5, 4, 8]),
      NeumorphicChartSeries('Last week', [2, 1, null, 3]),
    ],
  ),
  'pie': const NeumorphicPieChart(
    semanticLabel: 'Projects',
    slices: [
      NeumorphicPieSlice('Kitchen', 12),
      NeumorphicPieSlice('Bath', 7),
      NeumorphicPieSlice('Garden', 1),
      NeumorphicPieSlice('Other', 3),
    ],
  ),
  'sparkline': const NeumorphicSparkline(
    semanticLabel: 'Orders',
    values: [2, 5, 3, 8, 6],
  ),
  'columns': const NeumorphicColumnBars(
    semanticLabel: 'Hours a day',
    values: [5, 7, 0, 6, 3],
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    now: 4,
    forecast: 6,
  ),
  'two ways': const NeumorphicTwoWayBars(
    semanticLabel: 'Power',
    above: [2, 4, 6, 3, 1, 5],
    below: {1: 2, 3: 4},
    slots: 8,
    now: 5.4,
  ),
  'steps': const NeumorphicStepLine(
    semanticLabel: 'Warmth',
    readings: [(0, 18), (6, 19.5), (12, 21), (15, 20)],
    steps: [(0, 18), (8, 21), (20, 18)],
    now: 15,
    xMax: 24,
    yMin: 16,
    yMax: 24,
  ),
  'shares': const NeumorphicShareBars(
    title: 'Rooms',
    rows: [
      NeumorphicShare('Kitchen', '9.4', .53),
      NeumorphicShare('Bath', '3.1', .17),
    ],
  ),
  'people': const NeumorphicAvatarGroup([
    NeumorphicFace('NW', name: 'Nia'),
    NeumorphicFace('AK', name: 'Amir'),
    NeumorphicFace('JR', name: 'June'),
  ]),
  'a swatch': Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      for (final size in [16.0, 24.0, 48.0])
        NeumorphicPaletteSwatch(neumorphicPalettes.first, size: size),
    ],
  ),
  'a house': const NeumorphicRelief(
    title: '14',
    subtitle: 'Mill Lane',
    count: '*1 of 2* on',
    courses: [
      NeumorphicCourse('Upper', [
        NeumorphicBay(name: 'Study', figure: '18.2', note: 'Off'),
        NeumorphicBay(name: 'Bath', figure: '21', note: 'On', windowLight: .8),
      ]),
    ],
  ),
  'a small house': const NeumorphicRelief(
    title: '14',
    subtitle: 'Mill Lane',
    compact: true,
    courses: [
      NeumorphicCourse('Upper', [
        NeumorphicBay(name: 'Study', figure: '18.2', note: 'Off'),
        NeumorphicBay(name: 'Bath', figure: '21', note: 'On', windowLight: .8),
      ]),
    ],
  ),
};

Widget _page(Widget part, Brightness brightness) => NeumorphicApp(
  theme: NeumorphicThemeData.light(),
  darkTheme: NeumorphicThemeData.dark(),
  brightness: brightness,
  home: RepaintBoundary(
    key: const ValueKey('page'),
    child: Align(
      alignment: Alignment.topLeft,
      child: Padding(padding: const EdgeInsets.all(20), child: part),
    ),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts().entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(1206, 2700)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_page(part, brightness));
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        await tester.tapAt(tester.getCenter(find.byWidget(part)));
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      });
    }
  }
}
