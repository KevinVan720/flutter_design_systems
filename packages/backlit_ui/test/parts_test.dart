import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

import 'support.dart';

final _shot = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  BacklitEffects effects = BacklitEffects.full,
  BacklitThemeData? theme,
  double scale = 1,
  double width = 360,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(2400, 3000);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    BacklitApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? BacklitThemeData.dark(effects: effects),
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: page!,
      ),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: BacklitWall(
            isBounded: false,
            child: Padding(
              padding: const EdgeInsets.all(60),
              child: SizedBox(
                width: width,
                child: Center(heightFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

const _word = Text('Print');

// The picture's bytes, and how many of its pixels are clearly another colour in
// a second one.
Future<ByteData> _pixels(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

int _changed(ByteData a, ByteData b) {
  expect(a.lengthInBytes, b.lengthInBytes);
  var count = 0;
  for (var i = 0; i < a.lengthInBytes; i += 4) {
    var most = 0;
    for (var k = 0; k < 3; k++) {
      final d = (a.getUint8(i + k) - b.getUint8(i + k)).abs();
      if (d > most) most = d;
    }
    if (most > 80) count++;
  }
  return count;
}

// How much colour walls, panels and inks have by themselves.
const _grey = 10;

// The most colour of any pixel and the sum of all of it, without what the wall
// has by itself.
Future<({int most, double sum})> _colour(WidgetTester tester) async {
  final data = await _pixels(tester);
  var most = 0;
  var sum = 0.0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final p = [for (var k = 0; k < 3; k++) data.getUint8(i + k)]..sort();
    final chroma = p[2] - p[0];
    if (chroma > most) most = chroma;
    if (chroma > _grey) sum += chroma;
  }
  return (most: most, sum: sum);
}

// Every part that answers a press, on or off.
final Map<String, Widget Function(VoidCallback? act)> _pressed = {
  'button': (act) => BacklitButton(onPressed: act, child: const Text('Go')),
  'main button': (act) =>
      BacklitButton.primary(onPressed: act, child: const Text('Go')),
  'text button': (act) =>
      BacklitButton.text(onPressed: act, child: const Text('Go')),
  'icon button': (act) => BacklitIconButton(
    icon: const BacklitIcon(BacklitIcons.add),
    semanticLabel: 'Add',
    onPressed: act,
  ),
  'checkbox': (act) => BacklitCheckbox(
    value: false,
    onChanged: act == null ? null : (_) => act(),
  ),
  'switch': (act) =>
      BacklitSwitch(value: false, onChanged: act == null ? null : (_) => act()),
  'chip': (act) => BacklitChip(
    label: const Text('Print'),
    selected: false,
    onSelected: act == null ? null : (_) => act(),
  ),
  'card': (act) => BacklitCard(onTap: act, child: const Text('Open studio')),
  'row': (act) => BacklitListTile(title: const Text('Studio map'), onTap: act),
  'radio': (act) => BacklitRadioGroup<int>(
    options: const [1],
    groupValue: null,
    labelOf: (_) => 'Weekly',
    onChanged: act == null ? null : (_) => act(),
  ),
  'segment': (act) => BacklitSegmentedButton<int>(
    segments: const [BacklitSegment(value: 1, label: 'Day')],
    value: null,
    onChanged: act == null ? null : (_) => act(),
  ),
};

// What is on, chosen, main, or partly done.
Widget _lit() => const Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    BacklitButton.primary(onPressed: _none, child: Text('Start')),
    BacklitIconButton(
      icon: BacklitIcon(BacklitIcons.check),
      semanticLabel: 'Done',
      isSelected: true,
      onPressed: _none,
    ),
    BacklitCheckbox(value: true, onChanged: _any),
    BacklitSwitch(value: true, onChanged: _any),
    BacklitSlider(value: 0.6, onChanged: _any),
    BacklitChip(label: Text('Print'), selected: true, onSelected: _any),
    BacklitListTile(title: Text('Map'), selected: true, onTap: _none),
    BacklitProgressBar(value: 0.6),
    BacklitAvatar(initials: 'MR', active: true),
    BacklitSegmentedButton<int>(
      segments: [
        BacklitSegment(value: 1, label: 'Day'),
        BacklitSegment(value: 2, label: 'Week'),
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
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
  });

  for (final MapEntry(key: name, value: build) in _pressed.entries) {
    testWidgets('a $name answers a press, and none when it is off', (
      tester,
    ) async {
      var presses = 0;
      final target = find.descendant(
        of: find.byKey(_shot),
        matching: find.byType(BacklitSurface),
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
      await _show(tester, _lit(), effects: BacklitEffects.quiet);
      final quiet = await _colour(tester);
      await _show(tester, _lit(), effects: BacklitEffects.plain);
      final plain = await _colour(tester);
      expect(full.most, greaterThan(50));
      expect(quiet.sum, lessThan(full.sum * 0.85));
      expect(quiet.sum, greaterThan(0));
      expect(plain.most, lessThan(_grey));
    });

    testWidgets('for one kind of part', (tester) async {
      final theme = BacklitThemeData.dark().copyWith(
        switchStyle: BacklitEffects.plain.asStyle(),
      );
      await _show(
        tester,
        const BacklitSwitch(value: true, onChanged: _any),
        theme: theme,
      );
      expect((await _colour(tester)).most, lessThan(_grey));
      await _show(
        tester,
        const BacklitCheckbox(value: true, onChanged: _any),
        theme: theme,
      );
      expect((await _colour(tester)).most, greaterThan(20));
    });

    testWidgets('for one part, over its kind and the app', (tester) async {
      final dark = BacklitThemeData.dark(effects: BacklitEffects.plain);
      Widget button(BacklitStyle? style) => BacklitButton.primary(
        style: style,
        onPressed: _none,
        child: const Text('Start'),
      );
      await _show(tester, button(null), theme: dark);
      expect((await _colour(tester)).most, lessThan(_grey));
      await _show(
        tester,
        button(BacklitEffects.full.asStyle()),
        theme: dark.copyWith(buttonStyle: BacklitEffects.plain.asStyle()),
      );
      expect((await _colour(tester)).most, greaterThan(50));
    });

    testWidgets('one value at a time, the rest from the app', (tester) async {
      Widget button(BacklitStyle? style) => BacklitButton.primary(
        style: style,
        onPressed: _none,
        child: const Text('Start'),
      );
      await _show(tester, button(null));
      final all = (await _colour(tester)).sum;
      await _show(tester, button(const BacklitEffects(reach: 0.2).asStyle()));
      final near = (await _colour(tester)).sum;
      expect(near, lessThan(all * 0.9));
      expect(near, greaterThan(0));
      await _show(
        tester,
        button(const BacklitEffects(upper: 0, lower: 0).asStyle()),
      );
      expect((await _colour(tester)).most, lessThan(_grey));
    });
  });

  testWidgets('what is wrong is red, with light and without', (tester) async {
    for (final effects in [BacklitEffects.full, BacklitEffects.plain]) {
      await _show(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BacklitCheckbox(value: false, isError: true, onChanged: _any),
            BacklitTextField(errorText: 'x'),
          ],
        ),
        effects: effects,
      );
      expect((await _colour(tester)).most, greaterThan(80));
    }
  });

  testWidgets('a field has light at its rim while it is in use', (
    tester,
  ) async {
    await _show(tester, const BacklitTextField(labelText: 'Name'));
    expect((await _colour(tester)).most, lessThan(_grey));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect((await _colour(tester)).most, greaterThan(20));
    // The field lets go of its caret before the page goes.
    await tester.pumpWidget(const SizedBox());
  });

  group('segments', () {
    Widget sizes({bool expanded = true}) => BacklitSegmentedButton<int>(
      expanded: expanded,
      segments: const [
        BacklitSegment(value: 0, label: 'System'),
        BacklitSegment(value: 1, label: '100%'),
        BacklitSegment(value: 2, label: '150%'),
        BacklitSegment(value: 3, label: '200%'),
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
      await _show(tester, sizes(), width: 440);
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
    const row = BacklitListTile(
      title: Text('Proof the studio map'),
      trailing: Text('45 minutes'),
    );
    await _show(tester, row, width: 600);
    final words = find.text('Proof the studio map');
    final end = find.text('45 minutes');
    expect(tester.getCenter(end).dy, tester.getCenter(words).dy);
    await _show(tester, row, scale: 2, width: 300);
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(end).dy, greaterThan(tester.getCenter(words).dy));
    expect(tester.getTopLeft(end).dx, tester.getTopLeft(words).dx);
  });

  testWidgets('what is chosen is the only lit panel, from the first frame', (
    tester,
  ) async {
    const names = ['Today', 'Tasks', 'Team'];
    var at = 0;
    Widget build(int kind, StateSetter set) => switch (kind) {
      0 => BacklitTabBar(
        tabs: [for (final name in names) BacklitTab(label: name)],
        selectedIndex: at,
        onChanged: (i) => set(() => at = i),
      ),
      1 => BacklitSegmentedButton<int>(
        segments: [
          for (final (i, name) in names.indexed)
            BacklitSegment(value: i, label: name),
        ],
        value: at,
        onChanged: (i) => set(() => at = i),
      ),
      _ => SizedBox(
        height: 300,
        child: BacklitNavigationRail(
          extended: true,
          destinations: [
            for (final name in names)
              BacklitDestination(
                icon: const BacklitIcon(BacklitIcons.home),
                label: name,
              ),
          ],
          selectedIndex: at,
          onDestinationSelected: (i) => set(() => at = i),
        ),
      ),
    };
    for (var kind = 0; kind < 3; kind++) {
      at = 0;
      await show(
        tester,
        StatefulBuilder(builder: (context, set) => build(kind, set)),
      );
      await tester.tap(find.text('Team'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        expect(lit, findsOneWidget);
        expect(
          find.descendant(of: lit, matching: find.text('Team')),
          findsOneWidget,
        );
      }
      await tester.pumpAndSettle();
    }
  });

  // The web swaps the input under the keyboard for a new one where the field
  // moves to another node, and what was typed is gone.
  for (final (name, field) in [
    ('a name to hear', const BacklitSearchField(semanticLabel: 'Tasks')),
    ('a name to see', const BacklitSearchField(labelText: 'Tasks')),
    ('a hint alone', const BacklitSearchField(hintText: 'Search tasks')),
  ]) {
    testWidgets('a search field with $name stays the same for a screen reader '
        'as its button comes and goes', (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, field);
      final entry = find.byType(EditableText);
      final empty = tester.getSemantics(entry);
      expect(empty.flagsCollection.isTextField, isTrue);
      await tester.enterText(entry, 'note');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Clear'), findsOneWidget);
      final typed = tester.getSemantics(entry);
      expect(typed.id, empty.id);
      expect(typed.flagsCollection.isTextField, isTrue);
      expect(typed.value, 'note');
      semantics.dispose();
    });
  }

  testWidgets('a slider answers the arrow keys', (tester) async {
    var value = 0.5;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, set) =>
            BacklitSlider(value: value, onChanged: (v) => set(() => value = v)),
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
        builder: (context, set) => BacklitSelect<String>(
          items: const [
            BacklitSelectItem(value: 'a', label: 'Editor'),
            BacklitSelectItem(value: 'b', label: 'Viewer'),
            BacklitSelectItem(value: 'c', label: 'Owner', enabled: false),
          ],
          value: chosen,
          labelText: 'Role',
          onChanged: (v) => set(() => chosen = v),
        ),
      ),
    );
    await tester.tap(find.byType(BacklitSelect<String>));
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
      answer = await showBacklitDialog<bool>(
        context: page,
        builder: (context) => BacklitDialog(
          title: const Text('Delete?'),
          actions: [
            BacklitButton.primary(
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

  // Without light a line says it, and it must be told from the piece's own
  // edge and read on the darkest button too.
  final asked = <String, Widget Function({bool loading})>{
    'a button': ({loading = false}) =>
        BacklitButton(onPressed: () {}, loading: loading, child: _word),
    'a main button': ({loading = false}) =>
        BacklitButton.primary(onPressed: () {}, loading: loading, child: _word),
    'a main button that deletes': ({loading = false}) => BacklitButton.primary(
      onPressed: () {},
      isDestructiveAction: true,
      loading: loading,
      child: _word,
    ),
    'a chosen chip': ({loading = false}) =>
        BacklitChip(label: _word, selected: true, onSelected: (_) {}),
    'a slider': ({loading = false}) =>
        BacklitSlider(value: 0.5, onChanged: (_) {}),
  };
  for (final MapEntry(key: name, value: build) in asked.entries) {
    testWidgets('$name shows focus and work without light', (tester) async {
      for (final theme in [
        BacklitThemeData.dark(effects: BacklitEffects.plain),
        BacklitThemeData.light(effects: BacklitEffects.plain),
      ]) {
        await _show(tester, build(), theme: theme);
        final rest = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          _changed(rest, await _pixels(tester)),
          greaterThan(150),
          reason: 'focus, ${theme.colors.brightness}',
        );
        await tester.pumpWidget(const SizedBox());
        if (!name.contains('button')) continue;
        for (final still in [false, true]) {
          await _show(
            tester,
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: still),
                child: build(loading: true),
              ),
            ),
            theme: theme,
            settle: false,
          );
          await tester.pump(const Duration(seconds: 1));
          expect(
            _changed(rest, await _pixels(tester)),
            greaterThan(60),
            reason: 'work, ${theme.colors.brightness}, still: $still',
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  testWidgets('a tooltip is not said twice', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (message, tip) in [
      ('Delete', ''),
      ('Delete for all', 'Delete for all'),
    ]) {
      await show(
        tester,
        BacklitTooltip(
          message: message,
          child: BacklitIconButton(
            icon: const BacklitIcon(BacklitIcons.trash),
            semanticLabel: 'Delete',
            onPressed: () {},
          ),
        ),
      );
      final node = tester.getSemantics(find.byType(BacklitTooltip));
      expect(node.getSemanticsData().label, 'Delete');
      expect(node.getSemanticsData().tooltip, tip);
    }
    semantics.dispose();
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
    showBacklitToast(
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
