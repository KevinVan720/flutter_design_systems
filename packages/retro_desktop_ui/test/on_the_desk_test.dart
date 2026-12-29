// What draws no ground of its own takes the colour of the ground it lies on:
// straight on the desk, with no window round it, every part's words can be read.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'interactive_samples.dart';
import 'support.dart';

final _parts = <String, Widget Function()>{
  for (final MapEntry(:key, :value) in retroDesktopInteractiveSamples.entries)
    key: () => value(() {}),
  'RetroDesktopDatePicker': () => RetroDesktopDatePicker(
    value: DateTime(2026, 11, 6),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  'a row with all its words': () => RetroDesktopListTile(
    title: const Text('Passport'),
    subtitle: const Text('In the drawer'),
    trailing: const Text('9:30'),
    onPressed: () {},
  ),
  'a task that is done': () => RetroDesktopTaskRow(
    title: const Text('Book the van'),
    subtitle: const Text('Moving'),
    value: true,
    time: const Text('9:30'),
    onChanged: (_) {},
  ),
  'RetroDesktopDescriptionList': () => const RetroDesktopDescriptionList([
    RetroDesktopFact('Room', 'Hall'),
    RetroDesktopFact('Day', 'Monday'),
  ]),
  'RetroDesktopStat': () => const RetroDesktopStat(
    label: 'Revenue',
    value: r'$12,400',
    detail: 'vs last month',
  ),
  'RetroDesktopTimeline': () => const RetroDesktopTimeline(
    entries: [
      RetroDesktopTimelineEntry('Packed', time: '10 am', done: true),
      RetroDesktopTimelineEntry('Delivered', time: '2 pm'),
    ],
  ),
  'RetroDesktopStepProgress': () => const RetroDesktopStepProgress(
    count: 3,
    currentStep: 1,
    name: 'Checkout',
  ),
  'RetroDesktopMeter': () =>
      const RetroDesktopMeter(label: Text('Room capacity'), value: 6, max: 8),
  'RetroDesktopGauge': () =>
      const RetroDesktopGauge(value: 40, max: 100, label: 'Storage'),
  'RetroDesktopCounter': () => const RetroDesktopCounter(value: 12),
  'RetroDesktopLinearProgressIndicator': () =>
      const RetroDesktopLinearProgressIndicator(
        value: .4,
        label: Text('Copying'),
      ),
  'RetroDesktopEyebrow': () => const RetroDesktopEyebrow('Today'),
  'RetroDesktopHeadline': () => const RetroDesktopHeadline('Moving house'),
  'RetroDesktopLabel': () => const RetroDesktopLabel('Rooms'),
  'RetroDesktopSectionHeader': () => const RetroDesktopSectionHeader(
    Text('Rooms'),
    subtitle: Text('Four of six'),
  ),
  'RetroDesktopFieldset': () => const RetroDesktopFieldset(
    labelText: 'Alerts',
    helperText: 'By letter',
    errorText: 'Choose one',
    children: [Text('Orders')],
  ),
  'RetroDesktopEmptyState': () => const RetroDesktopEmptyState(
    title: Text('No letters'),
    message: Text('They come at ten.'),
  ),
  'RetroDesktopSuccessState': () => const RetroDesktopSuccessState(
    title: Text('Sent'),
    message: Text('It is on its way.'),
  ),
  'RetroDesktopLoadingState': () => const RetroDesktopLoadingState(
    title: Text('Opening'),
    message: Text('One moment.'),
  ),
};

// What draws a ground gives its own ink to what stands on it, on the desk too.
final _grounds = <String, Widget Function(Widget child)>{
  'RetroDesktopWell': (child) => RetroDesktopWell(child: child),
  'RetroDesktopSurface': (child) => RetroDesktopSurface(child: child),
  'RetroDesktopCard': (child) => RetroDesktopCard(child: child),
  'RetroDesktopWindow': (child) =>
      RetroDesktopWindow(title: const Text('Packing'), child: child),
  'RetroDesktopList': (child) => RetroDesktopList(children: [child]),
};

void main() {
  setUpAll(loadRetroDesktopFonts);

  for (final MapEntry(key: name, value: ground) in _grounds.entries) {
    _parts['words on a $name'] = () => ground(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _parts['a row with all its words']!(),
          _parts['RetroDesktopTimeline']!(),
          _parts['RetroDesktopFieldset']!(),
          const Text('Written by the app'),
        ],
      ),
    );
  }

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name, straight on the desk', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final shot = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: RetroDesktopApp(
            brightness: Brightness.light,
            home: Align(
              alignment: const Alignment(0, -.4),
              child: SizedBox(width: 340, child: part()),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await _unread(tester, shot), isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  // As the docs of RetroDesktopApp say it.
  testWidgets('on a surface, and on a ground of one\'s own that sets the '
      'colour of its words, a row takes the ink of a window', (tester) async {
    for (final (name, ground) in <(String, Widget Function(Widget))>[
      ('surface', (row) => RetroDesktopSurface(child: row)),
      (
        'own ground',
        (row) => Builder(
          builder: (context) {
            final c = context.retroDesktopTheme.colors;
            return DefaultTextStyle.merge(
              style: TextStyle(color: c.text),
              child: ColoredBox(color: c.platinum, child: row),
            );
          },
        ),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RetroDesktopApp(
          brightness: Brightness.light,
          home: Center(
            child: ground(
              RetroDesktopListTile(
                title: const Text('Passport'),
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      final words = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Passport'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        words.text.style!.color,
        RetroDesktopThemeData.classic(Brightness.light).colors.text,
        reason: name,
      );
    }
  });
}

/// The words that are too near the colour they stand on, as they are drawn.
Future<List<String>> _unread(WidgetTester tester, GlobalKey shot) async {
  final boundary =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, height, data) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    return (size.$1, size.$2, data!);
  }))!;
  double light(int rgb) => Color(0xFF000000 | rgb).computeLuminance() + .05;
  final faint = <String>[];
  for (final words in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final at = words.localToGlobal(Offset.zero) & words.size;
    if (words.text.toPlainText().trim().isEmpty || at.isEmpty) continue;
    final seen = <int, int>{};
    for (var y = math.max(0, at.top.floor()); y < at.bottom; y++) {
      for (var x = math.max(0, at.left.floor()); x < at.right; x++) {
        if (x >= width || y >= height) continue;
        final rgb = data.getUint32((y * width + x) * 4) >> 8;
        seen[rgb] = (seen[rgb] ?? 0) + 1;
      }
    }
    if (seen.isEmpty) continue;
    final ground = light(
      seen.entries.reduce((a, b) => b.value > a.value ? b : a).key,
    );
    final best = seen.keys
        .map(light)
        .map((it) => math.max(it, ground) / math.min(it, ground))
        .reduce(math.max);
    // A sign has only to be seen.
    final sign = words.text.toPlainText().runes.every((it) => it >= 0xE000);
    if (best < (sign ? 3 : 4.5)) {
      faint.add('"${words.text.toPlainText()}" ${best.toStringAsFixed(1)}');
    }
  }
  return faint;
}
