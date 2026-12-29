// What every design system's parts must do: figures in the reader's digits, a status bar that stands out from the page, an avatar group that keeps
// its letters.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/avatar_group.dart';
import 'package:ui_core_test/figures.dart';
import 'package:ui_core_test/status_bar.dart';

import 'roboto.dart';
import 'scene.dart';

void main() {
  SceneBinding.instance;

  Widget app(
    Widget child, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
  }) => GlassApp(
    brightness: brightness,
    locale: locale,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: DefaultTextStyle.merge(
      style: const TextStyle(fontFamily: roboto),
      child: child,
    ),
  );

  Widget wide(Widget child, [double width = 360]) =>
      SizedBox(width: width, child: child);
  final day = DateTime(2027, 3, 14, 15, 30),
      first = DateTime(2026),
      last = DateTime(2029);
  const series = [
    GlassChartSeries(label: 'Steps', values: [3, 8, 5, 12]),
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu'];

  testFigures(
    app: app,
    loadFonts: loadRoboto,
    parts: {
      'badge': () =>
          const GlassBadge(count: 12, child: SizedBox.square(dimension: 24)),
      'gauge': () => wide(const GlassGauge(value: .4, semanticLabel: 'Fuel')),
      'meter': () => wide(const GlassMeter(value: .4, semanticLabel: 'Fuel')),
      'meter with parts': () => wide(
        const GlassMeter.parts(
          semanticLabel: 'Storage',
          parts: [RawMeterPart('Apps', 62), RawMeterPart('Photos', 40)],
          total: 256,
          freeLabel: 'Free',
          legend: GlassMeterLegend.namesAndValues,
        ),
      ),
      'rating': () => GlassRating(value: 3, onChanged: (_) {}),
      'stepper': () => GlassStepper(value: 4, onChanged: (_) {}),
      'number field': () => _Live<double?>(
        4,
        (value, set) => wide(GlassNumberField(value: value, onChanged: set)),
      ),
      'one-time code': () => GlassOtpField(length: 4, onCompleted: (_) {}),
      'pagination': () =>
          wide(GlassPagination(index: 3, count: 12, onChanged: (_) {}), 700),
      'calendar': () => wide(
        GlassCalendar(
          value: day,
          onChanged: (_) {},
          firstDate: first,
          lastDate: last,
          showTime: true,
        ),
        400,
      ),
      'date picker': () => GlassDatePicker(
        value: day,
        onChanged: (_) {},
        firstDate: first,
        lastDate: last,
      ),
      'date wheel': () => wide(
        GlassDateWheel(
          value: day,
          onChanged: (_) {},
          mode: GlassDatePickerMode.dateAndTime,
        ),
        400,
      ),
      'avatar group': () => const GlassAvatarGroup(
        max: 2,
        children: [
          GlassAvatar(initials: 'MR'),
          GlassAvatar(initials: 'IL'),
          GlassAvatar(initials: 'WM'),
          GlassAvatar(initials: 'SO'),
        ],
      ),
      'slider': () => wide(
        GlassSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Sound'),
      ),
      'range slider': () => wide(
        GlassRangeSlider(
          values: const RawRangeValues(.2, .6),
          onChanged: (_) {},
        ),
      ),
      'step progress': () => wide(
        const GlassStepProgress(steps: ['Cart', 'Address', 'Done'], index: 1),
      ),
      'page dots': () => GlassPageDots(count: 4, index: 1, onChanged: (_) {}),
      'carousel': () => wide(
        GlassCarousel(
          itemCount: 4,
          titleBuilder: (context, index) => const Text('Lake'),
          itemBuilder: (context, index) => const SizedBox.expand(),
        ),
      ),
      'counter': () => const GlassCounter(value: 1284),
      'sound bars': () => wide(
        GlassSoundBars(
          levels: const [.2, .6, .4, .8],
          position: const Duration(seconds: 6),
          duration: const Duration(seconds: 21),
          onSeek: (_) {},
        ),
      ),
      'ruler': () =>
          wide(GlassRulerPicker(value: 12, onChanged: (_) {}, min: 0, max: 40)),
      'colour picker': () => wide(
        GlassColorPicker(
          // A colour's code is the same in every language: one without a digit.
          value: const Color(0xFFAABBCC),
          saved: const [Color(0xFFAABBCC)],
          onChanged: (_) {},
          mode: GlassColorPickerMode.sliders,
        ),
      ),
      'upload row': () =>
          wide(const GlassUploadRow(name: Text('Map'), progress: .4)),
      'bar chart': () => wide(
        const GlassBarChart(
          semanticLabel: 'Steps',
          categories: days,
          series: series,
        ),
      ),
      'line chart': () => wide(
        const GlassLineChart(
          semanticLabel: 'Steps',
          categories: days,
          series: series,
        ),
      ),
      'pie chart': () => wide(
        const GlassPieChart(
          semanticLabel: 'Time',
          slices: [
            GlassPieSlice(label: 'Walk', value: 12),
            GlassPieSlice(label: 'Rest', value: 30),
          ],
        ),
      ),
      'heatmap': () => wide(
        const GlassHeatmap(
          semanticLabel: 'Visits',
          values: [
            [1, 4],
            [9, 2],
          ],
          rowLabels: ['Mon', 'Tue'],
          columnLabels: ['Noon', 'Night'],
        ),
      ),
    },
  );

  testStatusBar(
    app: (brightness, home) => app(home, brightness: brightness),
    pages: {
      'a page with a bar': (context) => const Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: GlassNavigationBar(title: Text('Today')),
          ),
        ],
      ),
    },
  );

  testAvatarGroup(
    app: app,
    group: (people, size) => GlassAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people) GlassAvatar(initials: person.initials),
      ],
    ),
  );
}

// A part whose value the test keeps, as an app does.
class _Live<T> extends StatefulWidget {
  const _Live(this.start, this.build);

  final T start;
  final Widget Function(T value, ValueChanged<T> set) build;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.build(_value, (value) => setState(() => _value = value));
}
