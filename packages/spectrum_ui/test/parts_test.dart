import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

final _shot = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  SpectrumThemeData? theme,
  double scale = 1,
  double width = 360,
}) async {
  await tester.pumpWidget(
    SpectrumApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? SpectrumThemeData.dark(),
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: page!,
      ),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: SizedBox(
            width: width,
            child: Center(heightFactor: 1, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The most colour of any pixel, the sum of all of it, and how far to the right
// its middle is.
Future<({int most, double sum, double at})> _colour(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (width, bytes!);
  }))!;
  var most = 0;
  var sum = 0.0, moment = 0.0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final p = [for (var k = 0; k < 3; k++) data.getUint8(i + k)]..sort();
    final chroma = p[2] - p[0];
    if (chroma > most) most = chroma;
    sum += chroma;
    moment += chroma * (i ~/ 4 % width);
  }
  return (most: most, sum: sum, at: sum == 0 ? 0.0 : moment / sum);
}

// Every part that answers a press, on or off.
final Map<String, Widget Function(VoidCallback? act)> _pressed = {
  'button': (act) => SpectrumButton(onPressed: act, child: const Text('Go')),
  'main button': (act) =>
      SpectrumButton(onPressed: act, child: const Text('Go')),
  'text button': (act) =>
      SpectrumActionButton(onPressed: act, child: const Text('Go')),
  'icon button': (act) => SpectrumActionButton.icon(
    icon: const SpectrumIcon(SpectrumIcons.add),
    semanticLabel: 'Add',
    onPressed: act,
  ),
  'checkbox': (act) => SpectrumCheckbox(
    value: false,
    onChanged: act == null ? null : (_) => act(),
  ),
  'switch': (act) => SpectrumSwitch(
    value: false,
    onChanged: act == null ? null : (_) => act(),
  ),
  'chip': (act) => SpectrumTag(
    label: const Text('Print'),
    selected: false,
    onSelected: act == null ? null : (_) => act(),
  ),
  'card': (act) =>
      SpectrumCard(onPressed: act, child: const Text('Open studio')),
  'row': (act) =>
      SpectrumListTile(title: const Text('Studio map'), onPressed: act),
  'radio': (act) => SpectrumRadioGroup<int>(
    options: const [1],
    groupValue: null,
    labelOf: (_) => 'Weekly',
    onChanged: act == null ? null : (_) => act(),
  ),
  'segment': (act) => SpectrumSegmentedControl<int>(
    segments: const [SpectrumSegment(value: 1, label: 'Day')],
    value: 0,
    onChanged: act == null ? null : (_) => act(),
  ),
};

void _any(Object? value) {}

void main() {
  for (final MapEntry(key: name, value: build) in _pressed.entries) {
    testWidgets('a $name answers a press, and none when it is off', (
      tester,
    ) async {
      var presses = 0;
      // A radio is a ring that is painted, with its words.
      final target = name == 'radio'
          ? find.text('Weekly')
          : find.descendant(
              of: find.byKey(_shot),
              matching: find.byType(SpectrumSurface),
            );
      await _show(tester, build(() => presses++));
      await tester.tap(target.last);
      await tester.pumpAndSettle();
      expect(presses, 1);
      await _show(tester, build(null));
      await tester.tap(target.last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(presses, 1);
    });
  }

  testWidgets('what is wrong is red', (tester) async {
    await _show(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpectrumCheckbox(value: false, isError: true, onChanged: _any),
          SpectrumTextField(errorText: 'x'),
        ],
      ),
    );
    expect((await _colour(tester)).most, greaterThan(80));
  });

  testWidgets('a first line stands in a field for several where it does in one '
      'for one line, and at the top of a taller one', (tester) async {
    Future<(Rect, Rect)> shown({double? height, int lines = 4}) async {
      await tester.pumpWidget(
        SpectrumApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: height,
              child: SpectrumTextField(minLines: 1, maxLines: lines),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(SpectrumTextField)),
        tester.getRect(find.byType(EditableText)),
      );
    }

    final (field, line) = await shown(lines: 1);
    final (several, same) = await shown();
    expect(
      same.center.dy - several.center.dy,
      moreOrLessEquals(line.center.dy - field.center.dy, epsilon: 0.5),
    );
    final (tall, first) = await shown(height: 200);
    expect(tall.height, 200);
    expect(first.top - tall.top, lessThan(18));
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.mobile());

  group('segments', () {
    Widget sizes({bool expanded = true}) => SpectrumSegmentedControl<int>(
      expand: expanded,
      segments: const [
        SpectrumSegment(value: 0, label: 'System'),
        SpectrumSegment(value: 1, label: '100%'),
        SpectrumSegment(value: 2, label: '150%'),
        SpectrumSegment(value: 3, label: '200%'),
      ],
      value: 0,
      onChanged: _any,
    );
    Rect word(WidgetTester tester, String label) =>
        tester.getRect(find.text(label));

    testWidgets('are equal while every word has room', (tester) async {
      await _show(tester, sizes(), width: 600);
      final gaps = [
        word(tester, '100%').center.dx - word(tester, 'System').center.dx,
        word(tester, '200%').center.dx - word(tester, '150%').center.dx,
      ];
      expect(gaps[0], moreOrLessEquals(gaps[1], epsilon: 0.5));
    });

    testWidgets('break no word where they are narrow', (tester) async {
      await _show(tester, sizes(), width: 600);
      final line = word(tester, 'System').height;
      await _show(tester, sizes(), width: 390);
      expect(word(tester, 'System').height, line);
    });

    testWidgets('stand under each other for large text', (tester) async {
      await _show(tester, sizes(), width: 300, scale: 2);
      expect(tester.takeException(), isNull);
      expect(
        word(tester, '100%').top,
        greaterThan(word(tester, 'System').bottom - 1),
      );
    });
  });

  testWidgets("a row's end goes under its words for large text", (
    tester,
  ) async {
    const row = SpectrumListTile(
      title: Text('Proof the studio map'),
      trailing: Text('45 minutes'),
    );
    // The font of a test is wider than the look's own.
    await _show(tester, row, width: 520);
    final words = find.text('Proof the studio map');
    final end = find.text('45 minutes');
    expect(tester.getCenter(end).dy, tester.getCenter(words).dy);
    await _show(tester, row, scale: 2, width: 300);
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(end).dy, greaterThan(tester.getCenter(words).dy));
    expect(tester.getTopLeft(end).dx, tester.getTopLeft(words).dx);
  });

  testWidgets('a slider answers the arrow keys', (tester) async {
    var value = 0.5;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, set) => SpectrumSlider(
          value: value,
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(value, greaterThan(0.5));
  });

  testWidgets('a select opens, chooses and closes', (tester) async {
    String? chosen;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, set) => SpectrumPicker<String>(
          items: const [
            SpectrumPickerItem(value: 'a', label: 'Editor'),
            SpectrumPickerItem(value: 'b', label: 'Viewer'),
            SpectrumPickerItem(value: 'c', label: 'Owner', enabled: false),
          ],
          value: chosen,
          labelText: 'Role',
          onChanged: (v) => set(() => chosen = v),
        ),
      ),
    );
    await tester.tapAt(
      tester.getRect(find.byType(SpectrumPicker<String>)).bottomCenter -
          const Offset(0, 10),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Owner'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(chosen, isNull);
    await tester.tap(find.text('Viewer').hitTestable().first);
    await tester.pumpAndSettle();
    expect(chosen, 'b');
    expect(find.text('Editor').hitTestable(), findsNothing);
  });

  testWidgets('a dialog gives its answer, and Escape closes it', (
    tester,
  ) async {
    bool? answer;
    late BuildContext page;
    await _show(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.square(dimension: 10);
        },
      ),
    );
    Future<void> ask() async {
      answer = await showSpectrumDialog<bool>(
        context: page,
        builder: (context) => SpectrumDialog(
          title: const Text('Delete?'),
          actions: [
            SpectrumButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    }

    final first = ask();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await first;
    expect(answer, isTrue);
    final second = ask();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await second;
    expect(answer, isNull);
    expect(find.text('Delete?'), findsNothing);
  });

  testWidgets('a toast comes, answers and goes', (tester) async {
    late BuildContext page;
    var undone = 0;
    await _show(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.square(dimension: 10);
        },
      ),
    );
    showSpectrumToast(
      page,
      const Text('Task deleted'),
      actionLabel: const Text('Undo'),
      onAction: () => undone++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Task deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Task deleted'), findsNothing);
  });
}
