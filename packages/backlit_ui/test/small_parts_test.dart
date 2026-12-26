// The small parts for chats and agents: what changes in place, what arrives,
// what is at work.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

import 'support.dart';

const _levels = [0.2, 0.7, 0.4, 0.9, 0.5, 0.3, 0.8, 0.6];
const _length = Duration(seconds: 20);

const _change = [
  RawCodeLine('final hours = entries', number: 11),
  RawCodeLine(
    '    .reduce((a, b) => a + b);',
    number: 12,
    change: RawLineChange.removed,
  ),
  RawCodeLine(
    '    .fold(0.0, (a, b) => a + b);',
    number: 12,
    change: RawLineChange.added,
  ),
];

/// A part whose value a test changes.
class _Turns<T> extends StatefulWidget {
  const _Turns({super.key, required this.first, required this.builder});

  final T first;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_Turns<T>> createState() => _TurnsState<T>();
}

class _TurnsState<T> extends State<_Turns<T>> {
  late T value = widget.first;

  void turn(T to) => setState(() => value = to);

  @override
  Widget build(BuildContext context) => widget.builder(context, value);
}

void main() {
  loadTheLight();

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => BacklitApp(
        theme: brightness == Brightness.dark
            ? BacklitThemeData.dark()
            : BacklitThemeData.light(),
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => BacklitSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          BacklitAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => BacklitCounter(value: value),
      arrivingText: (text, done) => BacklitArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => BacklitFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => BacklitFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      workMark: (state, size) => BacklitWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          BacklitCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => BacklitSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: BacklitSoundBars.recording,
      timeline: (entries) => BacklitTimeline(
        entries: [
          for (final (title, mark) in entries)
            BacklitTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => BacklitCard(child: child),
        'card to press': (child) => BacklitCard(onTap: () {}, child: child),
        'panel': (child) => BacklitSurface(
          isWall: true,
          face: const BacklitFace(fill: Color(0xFF28262A), radius: 26),
          child: child,
        ),
        'row': (child) => BacklitListTile(title: child),
      },
      textField: BacklitTextField.new,
    ),
    loadFonts: backlitLoadFonts,
  );

  buildsEverywhere({
    'a swap': () => BacklitSwap<bool>(
      value: true,
      builder: (context, on) => const Text('Following'),
    ),
    'rows': () => BacklitAnimatedRows<String>(
      items: const ['Proof the studio map', 'Edit the walking route'],
      spacing: 8,
      itemBuilder: (context, item) => Text(item),
    ),
    'a counter': () => const BacklitCounter(value: 1204),
    'arriving text': () => BacklitArrivingText(
      'Six prints are ready for the hallway ',
      done: false,
      isNew: true,
    ),
    'marks': () => Wrap(
      children: [
        for (final state in RawWorkState.values) BacklitWorkMark(state: state),
      ],
    ),
    'code': () => const BacklitCodeBlock.lines(
      _change,
      label: 'hours.dart',
      lineNumbers: true,
    ),
    'code that wraps': () => BacklitCodeBlock(
      'flutter pub add backlit_ui && flutter run --release',
      wrap: true,
    ),
    'sound': () => BacklitSoundBars(
      levels: _levels,
      position: const Duration(seconds: 8),
      duration: _length,
      onSeek: (_) {},
    ),
    'a recording': () => const BacklitSoundBars.recording(0.6),
  });

  testWidgets('A swap goes from one piece to the other in place', (
    tester,
  ) async {
    final key = GlobalKey<_TurnsState<bool>>();
    await show(
      tester,
      _Turns<bool>(
        key: key,
        first: false,
        builder: (context, on) => BacklitSwap<bool>(
          value: on,
          builder: (context, on) => Text(on ? 'Following' : 'Follow'),
        ),
      ),
    );
    final before = tester.getSize(find.byType(BacklitSwap<bool>)).width;
    key.currentState!.turn(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsNothing);
    expect(
      tester.getSize(find.byType(BacklitSwap<bool>)).width,
      greaterThan(before),
    );
  });

  testWidgets('Rows come, go and move to their places', (tester) async {
    final key = GlobalKey<_TurnsState<List<String>>>();
    await show(
      tester,
      _Turns<List<String>>(
        key: key,
        first: const ['One', 'Two'],
        builder: (context, items) => BacklitAnimatedRows<String>(
          items: items,
          spacing: 8,
          itemBuilder: (context, item) => Text(item),
        ),
      ),
    );
    key.currentState!.turn(const ['Three', 'Two', 'One']);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Three'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('One')).dy,
      greaterThan(tester.getTopLeft(find.text('Two')).dy),
    );
    key.currentState!.turn(const ['Two']);
    await tester.pumpAndSettle();
    expect(find.text('Three'), findsNothing);
  });

  testWidgets('A counter is heard as its whole number', (tester) async {
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 1204,
        builder: (context, value) =>
            BacklitCounter(value: value, format: (value) => '$value h'),
      ),
    );
    key.currentState!.turn(1211);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.bySemanticsLabel('1211 h'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Words arrive in colour and settle as ink', (tester) async {
    final key = GlobalKey<_TurnsState<String>>();
    Future<void> build(BacklitThemeData theme) => show(
      tester,
      theme: theme,
      _Turns<String>(
        key: key,
        first: 'Six prints ',
        builder: (context, text) => BacklitArrivingText(text, done: false),
      ),
    );
    // The light wall has a little colour of its own.
    for (final theme in [BacklitThemeData.dark(), BacklitThemeData.light()]) {
      await build(theme);
      expect((await colour(tester)).most, lessThan(12));
      key.currentState!.turn('Six prints are ready for the hallway ');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect((await colour(tester)).most, greaterThan(40));
      await tester.pumpAndSettle();
      expect((await colour(tester)).most, lessThan(12));
      await tester.pumpWidget(const SizedBox());
    }
    await build(BacklitThemeData.dark(effects: BacklitEffects.plain));
    key.currentState!.turn('Six prints are ready for the hallway ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect((await colour(tester)).most, lessThan(12));
    await tester.pumpAndSettle();
  });

  testWidgets('A list stays at its end until its reader scrolls', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 30,
        builder: (context, count) => SizedBox(
          height: 200,
          child: BacklitFollowEnd(
            controller: scroll,
            newCount: count - 30,
            child: ListView(
              controller: scroll,
              children: [for (var i = 0; i < count; i++) Text('Row $i')],
            ),
          ),
        ),
      ),
    );
    expect(scroll.position.extentAfter, 0);
    expect(find.byType(RawButton), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    final kept = scroll.offset;
    final way = tester.getSize(
      find.descendant(
        of: find.byType(RawButton),
        matching: find.byType(BacklitSurface),
      ),
    );
    expect(way.width, way.height);
    key.currentState!.turn(33);
    await tester.pumpAndSettle();
    expect(scroll.offset, kept);
    expect(find.text('3 new'), findsOneWidget);
    await tester.tap(find.text('3 new'));
    await tester.pumpAndSettle();
    expect(scroll.position.extentAfter, 0);
    expect(find.byType(RawButton), findsNothing);
  });

  testWidgets('A long answer is read from its start', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final question = GlobalKey();
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 0,
        builder: (context, lines) => SizedBox(
          height: 200,
          child: BacklitFollowEnd(
            controller: scroll,
            keepInView: question,
            child: SingleChildScrollView(
              controller: scroll,
              child: Column(
                children: [
                  for (var i = 0; i < 20; i++) Text('Row $i'),
                  Text('How long is the route?', key: question),
                  for (var i = 0; i < lines; i++) Text('Line $i'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final list = tester.getRect(find.byType(BacklitFollowEnd));
    for (final lines in const [3, 12, 40]) {
      key.currentState!.turn(lines);
      await tester.pumpAndSettle();
    }
    final asked = tester.getRect(find.byKey(question));
    expect(asked.top, greaterThanOrEqualTo(list.top - 0.5));
    expect(asked.bottom, lessThan(list.center.dy));
  });

  testWidgets('Words that are no code run the way their reader reads', (
    tester,
  ) async {
    for (final direction in [null, TextDirection.rtl]) {
      await show(
        tester,
        BacklitCodeBlock('الممر', copyable: false, textDirection: direction),
        direction: TextDirection.rtl,
      );
      final block = tester.getRect(find.byType(BacklitCodeBlock));
      final word = tester.getRect(find.textContaining('الممر').last);
      expect(
        word.center.dx < block.center.dx,
        direction == null,
        reason: '$direction',
      );
    }
  });

  testWidgets('Lines too long for the block are a stop for Tab', (
    tester,
  ) async {
    BacklitFace face() => tester
        .widgetList<BacklitSurface>(
          find.descendant(
            of: find.byType(BacklitCodeBlock),
            matching: find.byType(BacklitSurface),
          ),
        )
        .first
        .face;
    await show(
      tester,
      BacklitCodeBlock('final route = ' * 12, copyable: false),
    );
    expect(face().line, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(face().line, 1);
  });

  testWidgets('Only work under way is lit', (tester) async {
    for (final state in RawWorkState.values) {
      await show(
        tester,
        BacklitWorkMark(state: state, size: 40),
        width: 60,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 600));
      final most = (await colour(tester)).most;
      switch (state) {
        case RawWorkState.working || RawWorkState.failed:
          expect(most, greaterThan(40), reason: '$state');
        case _:
          expect(most, lessThan(8), reason: '$state');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('A mark says its state, its own words, or nothing', (
    tester,
  ) async {
    await show(tester, const BacklitWorkMark(state: RawWorkState.done));
    expect(find.bySemanticsLabel('Done'), findsOneWidget);
    await show(
      tester,
      const BacklitWorkMark(state: RawWorkState.done, semanticLabel: 'Sent'),
    );
    expect(find.bySemanticsLabel('Sent'), findsOneWidget);
    await show(
      tester,
      const BacklitWorkMark(state: RawWorkState.done, semanticLabel: ''),
    );
    expect(find.bySemanticsLabel('Done'), findsNothing);
  });

  testWidgets('Code is copied without the lines taken away', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    var told = 0;
    await show(
      tester,
      BacklitCodeBlock.lines(
        _change,
        label: 'hours.dart',
        lineNumbers: true,
        onCopy: () => told++,
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Added')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Removed')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(copied, 'final hours = entries\n    .fold(0.0, (a, b) => a + b);');
    expect(told, 1);
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    testWidgets('Sound is moved through, $direction', (tester) async {
      final ltr = direction == TextDirection.ltr;
      final key = GlobalKey<_TurnsState<Duration>>();
      await show(
        tester,
        direction: direction,
        _Turns<Duration>(
          key: key,
          first: Duration.zero,
          builder: (context, at) => BacklitSoundBars(
            levels: _levels,
            position: at,
            duration: _length,
            onSeek: (to) => key.currentState!.turn(to),
          ),
        ),
      );
      final box = tester.getRect(find.byType(BacklitSoundBars));
      await tester.tapAt(
        Offset(box.left + box.width * (ltr ? 0.75 : 0.25), box.center.dy),
      );
      await tester.pumpAndSettle();
      expect(key.currentState!.value.inSeconds, closeTo(15, 1));
      final before = key.currentState!.value;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(
        ltr ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
      );
      await tester.pumpAndSettle();
      expect(key.currentState!.value, before - const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('The light stands in the sound while it plays', (tester) async {
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 5000,
        builder: (context, ms) => BacklitSoundBars(
          levels: _levels,
          position: Duration(milliseconds: ms),
          duration: _length,
        ),
      ),
    );
    expect((await colour(tester)).most, lessThan(8));
    for (var ms = 5050; ms <= 5400; ms += 50) {
      key.currentState!.turn(ms);
      await tester.pump(const Duration(milliseconds: 50));
    }
    final playing = await colour(tester);
    expect(playing.most, greaterThan(60));
    expect(playing.at, closeTo(0.25, 0.08));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect((await colour(tester)).most, lessThan(8));
  });
}
