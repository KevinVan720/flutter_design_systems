// The relief reaches the dials, the day's rail, the wall, the charts and the navigation, and where it is turned off a fine outline shows every control
// against the page, in light and dark mode.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/relief.dart';

/// The pixels [child] draws with [room] of the page round it under [theme], and how wide they are.
Future<(ByteData, int, int)> _draw(
  WidgetTester tester,
  NeumorphicThemeData theme,
  Widget child, {
  double room = 24,
}) async {
  tester.view.physicalSize = const Size(420, 520);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    NeumorphicApp(
      home: NeumorphicTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: theme.colors.background,
              child: Padding(padding: EdgeInsets.all(room), child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  return (await tester.runAsync(() async {
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // Two pixels to a point, as a phone or a good screen has: a line a point wide then fills at least one whole pixel
    // wherever a round edge lands.
    final image = await box.toImage(pixelRatio: 2);
    final bytes = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    return (bytes!, size.$1, size.$2);
  }))!;
}

double _luminance(int r, int g, int b) {
  double part(int v) {
    final c = v / 255;
    return c <= .03928
        ? c / 12.92
        : math.pow((c + .055) / 1.055, 2.4) as double;
  }

  return .2126 * part(r) + .7152 * part(g) + .0722 * part(b);
}

(int, int, int) _at(ByteData data, int width, int y, int x) {
  final o = (y * width + x) * 4;
  return (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2));
}

double _contrast((int, int, int) a, (int, int, int) b) {
  final x = _luminance(a.$1, a.$2, a.$3), y = _luminance(b.$1, b.$2, b.$3);
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// The contrast with the page of the strongest pixel in the first [deep] of the part's own, coming in from [side] of the
/// picture along its middle.
double _edge((ByteData, int, int) shot, {required bool side, int deep = 6}) {
  final (data, width, height) = shot;
  (int, int, int) at(int i) =>
      side ? _at(data, width, height ~/ 2, i) : _at(data, width, i, width ~/ 2);

  final page = at(0);
  var i = 0;
  while (i < (side ? width : height) - deep && at(i) == page) {
    i++;
  }
  var best = 1.0;
  for (var n = 0; n < deep; n++) {
    best = math.max(best, _contrast(at(i + n), page));
  }
  return best;
}

NeumorphicThemeData _off(NeumorphicThemeData t) =>
    t.copyWith(relief: t.relief.copyWith(distance: 0, intensity: 0));

final _pieces = <String, Widget>{
  'a dial': const SizedBox(
    width: 320,
    child: NeumorphicDial(
      value: 21,
      min: 10,
      max: 30,
      figure: '21',
      label: 'Room',
    ),
  ),
  'a small dial': const NeumorphicMiniDial(value: 40, figure: '40'),
  'a knob': NeumorphicKnob(value: .4, onChanged: (_) {}, semanticLabel: 'Bass'),
};

final _places = [
  for (final (icon, label) in [
    (NeumorphicGlyphs.ellipsis, 'Home'),
    (NeumorphicGlyphs.ellipsis, 'Search'),
  ])
    NeumorphicNavItem(icon: Icon(icon), label: Text(label)),
];

final _shown = <String, Widget>{
  ..._pieces,
  'a bar chart': const SizedBox(
    width: 320,
    child: NeumorphicBarChart(
      semanticLabel: 'Orders',
      labels: ['Jan', 'Feb'],
      series: [
        NeumorphicChartSeries('Orders', [12, 20]),
      ],
    ),
  ),
  'a navigation bar': SizedBox(
    width: 320,
    child: NeumorphicNavigationBar(
      items: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  ),
  'a navigation rail': SizedBox(
    height: 320,
    child: NeumorphicNavigationRail(
      items: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  ),
};

/// Charts whose well is given the look's own relief, so only what stands in it follows the theme's.
final _marks = <String, Widget>{
  for (final (name, chart) in [
    (
      'a column chart',
      NeumorphicColumnBars(
        style: _whole,
        values: const [3, 0, 5],
        labels: const ['Mon', 'Tue', 'Wed'],
        semanticLabel: 'Hours',
      ),
    ),
    (
      'a bar chart',
      NeumorphicBarChart(
        style: _whole,
        semanticLabel: 'Orders',
        labels: const ['Jan', 'Feb'],
        series: const [
          NeumorphicChartSeries('Orders', [12, 20]),
        ],
      ),
    ),
    (
      'a sparkline',
      const NeumorphicSparkline(semanticLabel: 'Orders', values: [3, 5, 4]),
    ),
  ])
    name: SizedBox(width: 320, child: chart),
};

final _whole = const NeumorphicReliefStyle(distance: 1, intensity: 1).asStyle();

final _controls = <String, Widget>{
  'a button': NeumorphicButton(onPressed: () {}, child: const Text('Save')),
  'an icon button': NeumorphicIconButton(
    const Icon(NeumorphicGlyphs.ellipsis),
    onPressed: () {},
    semanticLabel: 'More',
  ),
  'a switch': NeumorphicSwitch(value: false, onChanged: (_) {}),
  'a checkbox': NeumorphicCheckbox(
    value: false,
    onChanged: (_) {},
    semanticLabel: 'Agree',
  ),
  'a slider': SizedBox(
    width: 200,
    child: NeumorphicSlider(value: 0, onChanged: (_) {}),
  ),
  'a search': const SizedBox(
    width: 200,
    child: NeumorphicSearchField(hintText: 'Search'),
  ),
  'a knob': _pieces['a knob']!,
  'a small dial': _pieces['a small dial']!,
};

void main() {
  final own = NeumorphicThemeData.light();

  for (final MapEntry(key: name, value: part) in _shown.entries) {
    testWidgets('$name follows the relief', (tester) async {
      final (full, _, _) = await _draw(tester, own, part);
      final (half, _, _) = await _draw(
        tester,
        own.copyWith(relief: own.relief.copyWith(intensity: .5)),
        part,
      );
      final (none, _, _) = await _draw(tester, _off(own), part);
      List<int> of(ByteData data) => data.buffer.asUint8List();
      expect(of(half), isNot(orderedEquals(of(full))));
      expect(of(none), isNot(orderedEquals(of(half))));
    });
  }

  for (final MapEntry(key: name, value: chart) in _marks.entries) {
    testWidgets("$name's marks follow the relief", (tester) async {
      Future<List<int>> under(double intensity) async {
        final (data, _, _) = await _draw(
          tester,
          own.copyWith(relief: own.relief.copyWith(intensity: intensity)),
          chart,
        );
        return data.buffer.asUint8List();
      }

      final full = await under(1), low = await under(.25);
      expect(low, isNot(orderedEquals(full)));
      expect(await under(0), isNot(orderedEquals(low)));
    });
  }

  test("a chart's marks fade more slowly than its well", () {
    double marks(double intensity) => own
        .copyWith(relief: own.relief.copyWith(intensity: intensity))
        .chartRelief;
    expect(marks(1), 1);
    expect(marks(.25), .5);
    expect(marks(0), 0);
  });

  for (final theme in [own, NeumorphicThemeData.dark()]) {
    final mode = theme == own ? 'light' : 'dark';
    for (final MapEntry(key: name, value: part) in _controls.entries) {
      testWidgets('$name still shows with no relief, $mode', (tester) async {
        // At least as clear against the page as with its relief.
        final full = await _draw(tester, theme, part);
        final shot = await _draw(tester, _off(theme), part);
        for (final side in [true, false]) {
          expect(
            _edge(shot, side: side),
            greaterThanOrEqualTo(_edge(full, side: side)),
          );
        }
      });
    }
  }

  testWidgets('the outline waits until the relief is nearly gone', (
    tester,
  ) async {
    final button = _controls['a button']!;
    // The page's room, where the last of the relief falls, and the button's first points.
    double seen((ByteData, int, int) shot) {
      final (data, width, height) = shot;
      var best = 1.0;
      final page = _at(data, width, height ~/ 2, 0);
      for (var x = 0; x < 2 * (24 + 3); x++) {
        best = math.max(
          best,
          _contrast(_at(data, width, height ~/ 2, x), page),
        );
      }
      return best;
    }

    final fifth = await _draw(
      tester,
      own.copyWith(relief: own.relief.copyWith(intensity: .2)),
      button,
    );
    final tenth = await _draw(
      tester,
      own.copyWith(relief: own.relief.copyWith(intensity: .1)),
      button,
    );
    final none = await _draw(tester, _off(own), button);
    expect(seen(fifth), lessThan(seen(tenth)));
    expect(seen(tenth), lessThan(seen(none)));
  });
}
