import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

final _shot = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  AuroraEffects effects = AuroraEffects.full,
  AuroraThemeData? theme,
  double scale = 1,
  double width = 360,
}) async {
  await tester.pumpWidget(
    AuroraApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? AuroraThemeData.dark(effects: effects),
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
  'button': (act) => AuroraButton(onPressed: act, child: const Text('Go')),
  'main button': (act) =>
      AuroraButton.primary(onPressed: act, child: const Text('Go')),
  'text button': (act) =>
      AuroraButton.text(onPressed: act, child: const Text('Go')),
  'icon button': (act) => AuroraIconButton(
    icon: const AuroraIcon(AuroraIcons.add),
    semanticLabel: 'Add',
    onPressed: act,
  ),
  'checkbox': (act) => AuroraCheckbox(
    value: false,
    onChanged: act == null ? null : (_) => act(),
  ),
  'switch': (act) =>
      AuroraSwitch(value: false, onChanged: act == null ? null : (_) => act()),
  'chip': (act) => AuroraChip(
    label: const Text('Print'),
    selected: false,
    onSelected: act == null ? null : (_) => act(),
  ),
  'card': (act) => AuroraCard(onTap: act, child: const Text('Open studio')),
  'row': (act) => AuroraListTile(title: const Text('Studio map'), onTap: act),
  'radio': (act) => AuroraRadioGroup<int>(
    options: const [1],
    groupValue: null,
    labelOf: (_) => 'Weekly',
    onChanged: act == null ? null : (_) => act(),
  ),
  'segment': (act) => AuroraSegmentedButton<int>(
    segments: const [AuroraSegment(value: 1, label: 'Day')],
    value: null,
    onChanged: act == null ? null : (_) => act(),
  ),
};

// What is on, chosen, main, or partly done.
Widget _lit() => const Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    AuroraButton.primary(onPressed: _none, child: Text('Start')),
    AuroraIconButton(
      icon: AuroraIcon(AuroraIcons.check),
      semanticLabel: 'Done',
      isSelected: true,
      onPressed: _none,
    ),
    AuroraCheckbox(value: true, onChanged: _any),
    AuroraSwitch(value: true, onChanged: _any),
    AuroraSlider(value: 0.6, onChanged: _any),
    AuroraChip(label: Text('Print'), selected: true, onSelected: _any),
    AuroraListTile(title: Text('Map'), selected: true, onTap: _none),
    AuroraProgressBar(value: 0.6),
    AuroraAvatar(initials: 'MR', active: true),
    AuroraSegmentedButton<int>(
      segments: [
        AuroraSegment(value: 1, label: 'Day'),
        AuroraSegment(value: 2, label: 'Week'),
      ],
      value: 2,
      onChanged: _any,
    ),
  ],
);

void _none() {}
void _any(Object? value) {}

void main() {
  setUp(() async {
    // The program loads outside the tests' clock.
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  for (final MapEntry(key: name, value: build) in _pressed.entries) {
    testWidgets('a $name answers a press, and none when it is off', (
      tester,
    ) async {
      var presses = 0;
      final target = find.descendant(
        of: find.byKey(_shot),
        matching: find.byType(AuroraSurface),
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

  group('the light is turned down', () {
    testWidgets('for the app: less of it, then none', (tester) async {
      await _show(tester, _lit());
      final full = await _colour(tester);
      await _show(tester, _lit(), effects: AuroraEffects.quiet);
      final quiet = await _colour(tester);
      await _show(tester, _lit(), effects: AuroraEffects.plain);
      final plain = await _colour(tester);
      expect(full.most, greaterThan(60));
      expect(quiet.sum, lessThan(full.sum * 0.75));
      expect(quiet.sum, greaterThan(0));
      expect(plain.most, 0);
    });

    testWidgets('for one kind of part', (tester) async {
      final theme = AuroraThemeData.dark().copyWith(
        switchStyle: AuroraEffects.plain.asStyle(),
      );
      await _show(
        tester,
        const AuroraSwitch(value: true, onChanged: _any),
        theme: theme,
      );
      expect((await _colour(tester)).most, 0);
      await _show(
        tester,
        const AuroraCheckbox(value: true, onChanged: _any),
        theme: theme,
      );
      expect((await _colour(tester)).most, greaterThan(20));
    });

    testWidgets('for one part, over its kind and the app', (tester) async {
      final dark = AuroraThemeData.dark(effects: AuroraEffects.plain);
      Widget button(AuroraStyle? style) => AuroraButton.primary(
        style: style,
        onPressed: _none,
        child: const Text('Start'),
      );
      await _show(tester, button(null), theme: dark);
      expect((await _colour(tester)).most, 0);
      await _show(
        tester,
        button(AuroraEffects.full.asStyle()),
        theme: dark.copyWith(buttonStyle: AuroraEffects.plain.asStyle()),
      );
      expect((await _colour(tester)).most, greaterThan(60));
    });

    testWidgets('one value at a time, the rest from the app', (tester) async {
      Widget button(AuroraStyle? style) => AuroraButton.primary(
        style: style,
        onPressed: _none,
        child: const Text('Start'),
      );
      await _show(tester, button(null));
      final all = (await _colour(tester)).sum;
      await _show(tester, button(const AuroraEffects(rise: 0.3).asStyle()));
      final low = (await _colour(tester)).sum;
      expect(low, lessThan(all * 0.8));
      expect(low, greaterThan(0));
      await _show(tester, button(const AuroraEffects(falloff: 5).asStyle()));
      final steep = (await _colour(tester)).sum;
      expect(steep, lessThan(all));
    });

    testWidgets('the reach is how far an edge opens under a pointer', (
      tester,
    ) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final sums = <double>[];
      for (final reach in [0.0, 1.0]) {
        await mouse.moveTo(Offset.zero);
        await _show(
          tester,
          const AuroraCard(
            onTap: _none,
            child: SizedBox(width: 200, height: 90),
          ),
          effects: AuroraEffects(reach: reach),
        );
        await mouse.moveTo(tester.getCenter(find.byType(AuroraCard)));
        await tester.pumpAndSettle();
        sums.add((await _colour(tester)).sum);
      }
      expect(sums[1], greaterThan(sums[0]));
    });

    testWidgets('the curtain lies over a running card only', (tester) async {
      const card = AuroraCard(
        running: true,
        child: SizedBox(width: 200, height: 120),
      );
      // Where nothing drifts, the curtain is all that differs.
      Future<ByteData> picture(double curtain) async {
        await _show(
          tester,
          card,
          effects: AuroraEffects(drift: 0, curtain: curtain),
        );
        final box = _shot.currentContext!.findRenderObject()!;
        return (await tester.runAsync(() async {
          final image = await (box as RenderRepaintBoundary).toImage();
          final data = await image.toByteData();
          image.dispose();
          return data!;
        }))!;
      }

      final without = await picture(0), with_ = await picture(1);
      var brighter = 0;
      for (var i = 0; i < without.lengthInBytes; i++) {
        if (with_.getUint8(i) > without.getUint8(i) + 20) brighter++;
      }
      expect(brighter, greaterThan(100));
    });
  });

  testWidgets('a part has the same colours however far its page is scrolled', (
    tester,
  ) async {
    Future<(double, double)> at(double scrolled, {required bool list}) async {
      final scroll = ScrollController(initialScrollOffset: scrolled);
      addTearDown(scroll.dispose);
      final children = [
        const SizedBox(height: 311),
        Center(
          child: RepaintBoundary(
            key: _shot,
            child: const AuroraButton.primary(
              onPressed: _none,
              child: Text('Start'),
            ),
          ),
        ),
        const SizedBox(height: 2000),
      ];
      await tester.pumpWidget(
        AuroraApp(
          key: UniqueKey(),
          theme: AuroraThemeData.dark(),
          home: list
              ? ListView(controller: scroll, children: children)
              : SingleChildScrollView(
                  controller: scroll,
                  child: Column(children: children),
                ),
        ),
      );
      await tester.pumpAndSettle();
      final colour = await _colour(tester);
      return (colour.sum, colour.at);
    }

    for (final list in [true, false]) {
      expect(await at(157, list: list), await at(0, list: list));
    }
  });

  testWidgets('what is wrong is red, with light and without', (tester) async {
    for (final effects in [AuroraEffects.full, AuroraEffects.plain]) {
      await _show(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AuroraCheckbox(value: false, isError: true, onChanged: _any),
            AuroraTextField(errorText: 'x'),
          ],
        ),
        effects: effects,
      );
      expect((await _colour(tester)).most, greaterThan(80));
    }
  });

  testWidgets('a first line stands in the middle of a field for several, and '
      'at the top of a taller one', (tester) async {
    Future<(Rect, Rect)> shown({double? height}) async {
      await tester.pumpWidget(
        AuroraApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: height,
              child: const AuroraTextField(minLines: 1, maxLines: 4),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(AuroraTextField)),
        tester.getRect(find.byType(EditableText)),
      );
    }

    final (field, line) = await shown();
    expect(line.center.dy, moreOrLessEquals(field.center.dy, epsilon: 0.5));
    final (tall, first) = await shown(height: 200);
    expect(tall.height, 200);
    expect(first.top - tall.top, lessThan(16));
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a field lights the place of its caret', (tester) async {
    final text = TextEditingController(text: 'A');
    addTearDown(text.dispose);
    await _show(tester, AuroraTextField(controller: text, labelText: 'Name'));
    expect((await _colour(tester)).most, 0);
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    final before = await _colour(tester);
    expect(before.most, greaterThan(20));
    await tester.enterText(find.byType(EditableText), 'A much longer name');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    final after = await _colour(tester);
    expect(after.at, greaterThan(before.at + 40));
    // It goes out where it was.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    expect((await _colour(tester)).at, moreOrLessEquals(after.at, epsilon: 12));
    // The field lets go of its caret before the page goes.
    await tester.pumpWidget(const SizedBox());
  });

  group('segments', () {
    Widget sizes({bool expanded = true}) => AuroraSegmentedButton<int>(
      expanded: expanded,
      segments: const [
        AuroraSegment(value: 0, label: 'System'),
        AuroraSegment(value: 1, label: '100%'),
        AuroraSegment(value: 2, label: '150%'),
        AuroraSegment(value: 3, label: '200%'),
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
      expect(word(tester, '100%').top, word(tester, 'System').top);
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
    const row = AuroraListTile(
      title: Text('Proof the studio map'),
      trailing: Text('45 minutes'),
    );
    await _show(tester, row);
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
        builder: (context, set) =>
            AuroraSlider(value: value, onChanged: (v) => set(() => value = v)),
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
        builder: (context, set) => AuroraSelect<String>(
          items: const [
            AuroraSelectItem(value: 'a', label: 'Editor'),
            AuroraSelectItem(value: 'b', label: 'Viewer'),
            AuroraSelectItem(value: 'c', label: 'Owner', enabled: false),
          ],
          value: chosen,
          labelText: 'Role',
          onChanged: (v) => set(() => chosen = v),
        ),
      ),
    );
    await tester.tap(find.byType(AuroraSelect<String>));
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
      answer = await showAuroraDialog<bool>(
        context: page,
        builder: (context) => AuroraDialog(
          title: const Text('Delete?'),
          actions: [
            AuroraButton.primary(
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
    showAuroraToast(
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
