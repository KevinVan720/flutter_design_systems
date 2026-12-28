// Pickers in a page that scrolls, and pickers that change while a finger holds
// them: disabled, fewer rows, another scale, a value the app does not take.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _picker = ValueKey('picker');

/// What a picker is given now, and what the app has heard.
class _App<T> {
  _App(this.value, {this.takes = true});

  T value;
  bool takes;
  bool enabled = true;

  /// The room between a ruler's ticks, or a wheel's row height.
  double space = 10;
  int rows = 10;
  final List<T> changed = [];
  final List<T> ended = [];
  late StateSetter update;

  Widget show(Widget Function(ValueChanged<T>? onChanged) picker) =>
      StatefulBuilder(
        builder: (context, setState) {
          update = setState;
          return picker(
            !enabled
                ? null
                : (next) {
                    changed.add(next);
                    if (takes) setState(() => value = next);
                  },
          );
        },
      );
}

Widget _centred(Widget child, {TextDirection? direction}) => harness(
  textDirection: direction ?? TextDirection.ltr,
  Center(child: child),
);

Widget _inPage(Widget child) => harness(
  ListView(
    children: [
      const SizedBox(height: 200),
      Center(child: child),
      const SizedBox(height: 3000),
    ],
  ),
);

double _scrolled(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

Future<void> _drag(WidgetTester tester, Offset from, Offset by) async {
  final finger = await tester.startGesture(from);
  for (var i = 0; i < 10; i++) {
    await finger.moveBy(by / 10);
    await tester.pump(const Duration(milliseconds: 16));
  }
  // It rests before it goes up: no fling.
  await tester.pump(const Duration(milliseconds: 300));
  await finger.up();
  await tester.pumpAndSettle();
}

void main() {
  group('RawDialPicker', () {
    late _App<double> app;
    late RawDialDetails shown;
    Widget dial({double step = 1, double sweep = 3 * 3.14159265 / 2}) =>
        app.show(
          (onChanged) => RawDialPicker(
            value: app.value,
            step: step,
            sweepAngle: sweep,
            onChanged: onChanged,
            onChangeEnd: app.ended.add,
            autofocus: true,
            builder: (_, details) {
              shown = details;
              return const SizedBox.square(key: _picker, dimension: 160);
            },
          ),
        );
    setUp(() => app = _App(50));

    testWidgets('in a page, a drag round the ring turns it and any other '
        'scrolls', (tester) async {
      await tester.pumpWidget(_inPage(dial()));
      final centre = tester.getCenter(find.byKey(_picker));
      for (final (from, by, turns) in const [
        // Up from the text in the middle, and across the ring's top.
        (Offset(20, 5), Offset(0, -100), false),
        (Offset(0, -70), Offset(0, -100), false),
        // Up the left side, as the ring goes.
        (Offset(-75, 30), Offset(0, -80), true),
        (Offset(75, 30), Offset(0, -80), true),
      ]) {
        app.changed.clear();
        app.ended.clear();
        await _drag(tester, centre + from, by);
        expect(app.changed.isNotEmpty, turns, reason: '$from');
        expect(app.ended.length, turns ? 1 : 0, reason: '$from');
        expect(_scrolled(tester) > 50, !turns, reason: '$from');
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        await tester.pump();
      }
    });

    testWidgets('a mouse and a tap point it at once', (tester) async {
      await tester.pumpWidget(_inPage(dial()));
      final top = tester.getCenter(find.byKey(_picker)) + const Offset(1, -70);
      final mouse = await tester.startGesture(
        top + const Offset(69, 70),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(app.changed, hasLength(1));
      expect(shown.states, contains(WidgetState.dragged));
      await mouse.up();
      await tester.pump();
      expect(shown.states, isNot(contains(WidgetState.dragged)));
      await tester.tapAt(top);
      await tester.pump();
      expect(app.value, 50);
      expect(app.ended, hasLength(2));
    });

    testWidgets('through the gap it does not get from one end to the other', (
      tester,
    ) async {
      await tester.pumpWidget(_centred(dial()));
      final centre = tester.getCenter(find.byKey(_picker));
      final finger = await tester.startGesture(centre + const Offset(70, 40));
      Future<void> across(double from, double to) async {
        for (var i = 0; i <= 12; i++) {
          await finger.moveTo(centre + Offset(from + (to - from) * i / 12, 75));
          await tester.pump();
        }
      }

      await across(60, -60);
      expect(app.value, 100);
      expect(app.changed, isNot(contains(0)));
      // On up the other side it stays there, and turns back with the finger.
      await finger.moveTo(centre + const Offset(-75, 0));
      expect(app.value, 100);
      await across(-60, 60);
      await finger.moveTo(centre + const Offset(75, 10));
      await tester.pump();
      expect(app.value, inInclusiveRange(80, 95));
      await finger.up();
    });

    testWidgets('disabled while a finger holds it, nobody does any more', (
      tester,
    ) async {
      await tester.pumpWidget(_centred(dial()));
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(_picker)) + const Offset(0, -70),
      );
      await finger.moveBy(const Offset(40, 10));
      await tester.pump();
      expect(shown.states, contains(WidgetState.dragged));
      app.update(() => app.enabled = false);
      await tester.pump();
      await finger.up();
      app.update(() => app.enabled = true);
      await tester.pump();
      expect(shown.states, isNot(contains(WidgetState.dragged)));
    });
  });

  // Its values are 0, 30, 60 and 90, as a browser's range input has them.
  for (final (name, build) in <(String, Widget Function(_App<double> app))>[
    (
      'RawDialPicker',
      (app) => app.show(
        (onChanged) => RawDialPicker(
          value: app.value,
          step: 30,
          onChanged: onChanged,
          autofocus: true,
          builder: (_, _) => const SizedBox.square(dimension: 160),
        ),
      ),
    ),
    (
      'RawRulerPicker',
      (app) => app.show(
        (onChanged) => SizedBox(
          width: 400,
          height: 60,
          child: RawRulerPicker(
            value: app.value,
            step: 30,
            onChanged: onChanged,
            autofocus: true,
            tickBuilder: (_, _) => const SizedBox(),
          ),
        ),
      ),
    ),
  ]) {
    testWidgets('$name: the keys go step by step where the steps do not fill '
        'the range', (tester) async {
      final app = _App<double>(0);
      await tester.pumpWidget(_centred(build(app)));
      await tester.pumpAndSettle();
      Future<void> press(LogicalKeyboardKey key, double value) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(app.value, value, reason: key.debugName);
      }

      for (final value in [30.0, 60.0, 90.0, 90.0]) {
        await press(LogicalKeyboardKey.arrowRight, value);
      }
      await press(LogicalKeyboardKey.arrowLeft, 60);
      await press(LogicalKeyboardKey.home, 0);
      await press(LogicalKeyboardKey.end, 90);
      // From a value between two steps, the next one that way.
      app.update(() => app.value = 45);
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.arrowRight, 60);
      app.update(() => app.value = 45);
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.arrowLeft, 30);
      app.update(() => app.value = 100);
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.arrowRight, 100);
      await press(LogicalKeyboardKey.arrowLeft, 90);
    });
  }

  group('RawRulerPicker', () {
    late _App<double> app;
    late RawRulerDetails shown;
    Widget ruler({
      double max = 100,
      Axis axis = Axis.horizontal,
      RawRulerTickBuilder? tickBuilder,
    }) => app.show(
      (onChanged) => SizedBox(
        key: _picker,
        width: axis == Axis.horizontal ? 400 : 60,
        height: axis == Axis.horizontal ? 60 : 400,
        child: RawRulerPicker(
          value: app.value,
          max: max,
          axis: axis,
          spacing: app.space,
          onChanged: onChanged,
          onChangeEnd: app.ended.add,
          tickBuilder: tickBuilder ?? (_, _) => const SizedBox(width: 2),
          builder: (_, details, scale) {
            shown = details;
            return scale;
          },
        ),
      ),
    );
    setUp(() => app = _App(50));

    Future<void> wheel(WidgetTester tester, Offset by) async {
      final mouse = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(tester.getCenter(find.byKey(_picker)));
      await tester.sendEventToBinding(mouse.scroll(by));
      await tester.pumpAndSettle();
    }

    testWidgets('it shows its value while the spacing changes', (tester) async {
      await tester.pumpWidget(_centred(ruler()));
      app.update(() => app.space = 20);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 32));
        expect(shown.value, 50);
      }
      // In a drag too.
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(_picker)),
      );
      await finger.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(shown.value, 52);
      app.update(() => app.space = 10);
      await tester.pump();
      expect(shown.value, 52);
      await finger.moveBy(const Offset(-10, 0));
      await tester.pump();
      expect(shown.value, 53);
      await finger.up();
      await tester.pumpAndSettle();
      expect((app.value, app.ended.single), (53, 53));
    });

    testWidgets('a tick stays the same one as the scale moves', (tester) async {
      await tester.pumpWidget(
        _centred(ruler(tickBuilder: (_, tick) => _Tick(tick.value))),
      );
      await _drag(
        tester,
        tester.getCenter(find.byKey(_picker)),
        const Offset(-90, 0),
      );
      expect(app.value, isNot(50));
      for (final tick in tester.stateList<_TickState>(find.byType(_Tick))) {
        expect(tick.first, tick.widget.value);
      }
    });

    testWidgets('a wheel over it scrolls the page, unless it turns the way '
        'of the scale', (tester) async {
      await tester.pumpWidget(_inPage(ruler()));
      await wheel(tester, const Offset(0, 100));
      expect((_scrolled(tester), app.value), (100, 50));
      await wheel(tester, const Offset(0, -100));
      await wheel(tester, const Offset(30, 4));
      expect((_scrolled(tester), app.value), (0, 53));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await wheel(tester, const Offset(0, 30));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect((_scrolled(tester), app.value), (0, 56));
      // Nothing round it scrolls: the wheel is its own, as before.
      app.value = 50;
      await tester.pumpWidget(_centred(ruler()));
      await tester.pumpAndSettle();
      await wheel(tester, const Offset(0, 30));
      expect(app.value, 53);
      // Upright, it takes the wheel until it is at its end.
      app.value = 98;
      await tester.pumpWidget(_inPage(ruler(axis: Axis.vertical)));
      await tester.pumpAndSettle();
      await wheel(tester, const Offset(0, -100));
      expect((_scrolled(tester), app.value), (0, 100));
      app.value = 0;
      await tester.pumpWidget(_inPage(ruler(axis: Axis.vertical)));
      await tester.pumpAndSettle();
      await wheel(tester, const Offset(0, 100));
      expect((_scrolled(tester), app.value), (100, 0));
    });

    testWidgets('disabled in a drag it stands at the value', (tester) async {
      await tester.pumpWidget(_centred(ruler()));
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(_picker)),
      );
      for (var i = 0; i < 10; i++) {
        if (i == 5) app.update(() => app.enabled = false);
        await finger.moveBy(const Offset(-14, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(shown.value, app.value);
      expect(app.ended, everyElement(app.value));
      expect(shown.states, isNot(contains(WidgetState.dragged)));
    });

    testWidgets('it goes back where the app does not take the value', (
      tester,
    ) async {
      app.takes = false;
      await tester.pumpWidget(_centred(ruler()));
      await _drag(
        tester,
        tester.getCenter(find.byKey(_picker)),
        const Offset(-100, 0),
      );
      expect(app.changed.last, 60);
      expect(shown.value, 50);
    });

    testWidgets('after a fling it only gets slower', (tester) async {
      double? place;
      await tester.pumpWidget(
        _centred(
          ruler(
            max: 1000,
            tickBuilder: (_, tick) {
              if (tick.value == 60) place = tick.distance;
              return const SizedBox(width: 2);
            },
          ),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(_picker)),
      );
      const frame = Duration(milliseconds: 16);
      var time = Duration.zero;
      for (var i = 0; i < 6; i++) {
        time += frame;
        await finger.moveBy(const Offset(-8, 0), timeStamp: time);
        await tester.pump(frame);
      }
      await finger.up(timeStamp: time);
      var last = 8.5;
      for (var i = 0; i < 8; i++) {
        final before = place!;
        await tester.pump(frame);
        final by = before - place!;
        expect(by, lessThanOrEqualTo(last + 0.01));
        if (i > 0) last = by;
      }
      await tester.pumpAndSettle();
      expect(app.ended, [app.value]);
      expect(app.value, greaterThan(55));
    });
  });

  group('RawColorArea and RawColorSlider', () {
    late RawColorController color;
    setUp(() {
      color = RawColorController(
        const HSVColor.fromAHSV(1, 200, 0.5, 0.5).toColor(),
      );
    });
    tearDown(() => color.dispose());
    Widget area() => SizedBox(
      key: _picker,
      width: 200,
      height: 160,
      child: RawColorArea(
        controller: color,
        builder: (_, _) => const SizedBox.expand(),
        thumbBuilder: (_, _) => const SizedBox.square(dimension: 20),
      ),
    );

    testWidgets('in a page a finger goes up on the area', (tester) async {
      await tester.pumpWidget(_inPage(area()));
      final from = tester.getTopLeft(find.byKey(_picker));
      await _drag(tester, from + const Offset(100, 140), const Offset(0, -100));
      expect((_scrolled(tester), color.brightness), (0, 0.75));
    });

    testWidgets('a finger that scrolls the page from a slider changes '
        'nothing', (tester) async {
      await tester.pumpWidget(
        _inPage(
          SizedBox(
            key: _picker,
            width: 200,
            child: RawColorSlider(
              controller: color,
              channel: RawColorChannel.hue,
              trackBuilder: (_, _, _) => const SizedBox(height: 12),
              thumbBuilder: (_, _) => const SizedBox.square(dimension: 20),
            ),
          ),
        ),
      );
      final before = color.hue;
      final from =
          tester.getTopLeft(find.byKey(_picker)) + const Offset(30, 20);
      await _drag(tester, from, const Offset(0, -100));
      expect(_scrolled(tester), greaterThan(50));
      expect(color.hue, before);
      await tester.drag(find.byKey(_picker), const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.tapAt(from);
      expect(color.hue, lessThan(before));
      await _drag(tester, from, const Offset(100, 0));
      expect(color.hue, greaterThan(before));
    });

    testWidgets('a screen reader sets the brightness and the saturation', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_centred(area()));
      final nodes = find.semantics.byAction(SemanticsAction.increase);
      expect(nodes, findsExactly(2));
      for (final node in nodes.evaluate().toList()) {
        node.owner!.performAction(node.id, SemanticsAction.increase);
      }
      expect(color.brightness, moreOrLessEquals(0.6, epsilon: 0.01));
      expect(color.saturation, moreOrLessEquals(0.6, epsilon: 0.01));
      handle.dispose();
    });
  });

  group('RawPicker', () {
    late _App<int> app;
    late Set<int> selected;
    setUp(() {
      app = _App(0);
      selected = {};
    });
    Widget wheel({int? disabled, bool looping = false}) => app.show(
      (onChanged) => SizedBox(
        key: _picker,
        width: 200,
        height: 200,
        child: RawPicker(
          columns: (_) => [
            RawPickerColumn(
              itemCount: app.rows,
              itemLabel: (row) => '$row',
              isItemEnabled: (row) => row != disabled,
              looping: looping,
            ),
          ],
          selection: [app.value],
          onChanged: onChanged == null
              ? null
              : (rows) => onChanged(rows.single),
          itemExtent: app.space * 4,
          squeeze: 1,
          diameterRatio: 100,
          itemBuilder: (_, item) {
            item.selected
                ? selected.add(item.index)
                : selected.remove(item.index);
            return Center(child: Text(item.label));
          },
        ),
      ),
    );
    // How far [row] stands from the middle.
    double off(WidgetTester tester, int row) =>
        tester.getCenter(find.text('$row')).dy -
        tester.getCenter(find.byKey(_picker)).dy;
    Offset centre(WidgetTester tester) => tester.getCenter(find.byKey(_picker));

    testWidgets('disabled while a finger turns it, it goes back to its row', (
      tester,
    ) async {
      await tester.pumpWidget(_centred(wheel()));
      final finger = await tester.startGesture(centre(tester));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(0, -12));
        await tester.pump(const Duration(milliseconds: 16));
      }
      app.update(() => app.enabled = false);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await finger.up();
      await tester.pumpAndSettle();
      expect(off(tester, 0), moreOrLessEquals(0));
      expect(app.changed, isEmpty);
    });

    testWidgets('one row left while a finger turns it', (tester) async {
      await tester.pumpWidget(_centred(wheel()));
      final finger = await tester.startGesture(centre(tester));
      await finger.moveBy(const Offset(0, -30));
      await finger.moveBy(const Offset(0, -30));
      await tester.pump();
      selected.clear();
      app.update(() => app.rows = 1);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await finger.up();
      await tester.pumpAndSettle();
      expect(off(tester, 0), moreOrLessEquals(0));
      expect(selected, {0});
    });

    testWidgets('it goes back from a row the app does not take, told once', (
      tester,
    ) async {
      app.takes = false;
      await tester.pumpWidget(_centred(wheel()));
      await _drag(tester, centre(tester), const Offset(0, -100));
      expect(app.changed, [2]);
      expect(off(tester, 0), moreOrLessEquals(0));
      app.changed.clear();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(app.changed, [1]);
      expect(off(tester, 0), moreOrLessEquals(0));
      expect(selected, {0});
    });

    testWidgets('with fewer rows, the one in the middle is selected', (
      tester,
    ) async {
      for (final looping in [false, true]) {
        app = _App(9);
        selected = {};
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_centred(wheel(looping: looping)));
        await tester.pumpAndSettle();
        selected.clear();
        app.update(
          () => app
            ..rows = 3
            ..value = 2,
        );
        await tester.pumpAndSettle();
        expect(selected, {2}, reason: 'looping: $looping');
        expect(app.changed, isEmpty);
      }
    });

    testWidgets('it stays at its row while the rows get higher', (
      tester,
    ) async {
      app.value = 6;
      await tester.pumpWidget(_centred(wheel()));
      for (final space in [15.0, 8.0]) {
        app.update(() => app.space = space);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(off(tester, 6), moreOrLessEquals(0));
        }
      }
      // On its way to a row, and in a fling, it gets there in the new rows.
      app.update(() => app.value = 3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      app.update(() => app.space = 12);
      await tester.pumpAndSettle();
      expect(off(tester, 3), moreOrLessEquals(0));
      await tester.fling(find.byKey(_picker), const Offset(0, -60), 600);
      await tester.pump(const Duration(milliseconds: 60));
      app.update(() => app.space = 10);
      await tester.pumpAndSettle();
      expect(app.value, greaterThan(3));
      expect(off(tester, app.value), moreOrLessEquals(0));
      expect(selected, {app.value});
    });

    testWidgets('a finger past a disabled row gets to the next one, there and '
        'back', (tester) async {
      await tester.pumpWidget(_centred(wheel(disabled: 1)));
      await _drag(tester, centre(tester), const Offset(0, -20 - 1.2 * 40));
      expect(app.value, 2);
      await _drag(tester, centre(tester), const Offset(0, 20 + 1.2 * 40));
      expect(app.value, 0);
    });
  });

  testWidgets('RawCalendarDatePicker: a screen reader hears the day when the '
      'days get the focus, not at the arrow of the month', (tester) async {
    final controller = RawCalendarController(
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      selectedDate: DateTime(2026, 3, 30),
    );
    addTearDown(controller.dispose);
    final arrow = FocusNode();
    final days = FocusNode();
    addTearDown(arrow.dispose);
    addTearDown(days.dispose);
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
            child: Center(
              child: SizedBox(
                width: 320,
                child: RawCalendarDatePicker(
                  controller: controller,
                  focusNode: days,
                  headerBuilder: (_, _) => RawButton(
                    focusNode: arrow,
                    onPressed: () {},
                    builder: (_, _, child) => child!,
                    child: const Text('Previous month'),
                  ),
                  dayBuilder: (_, day, _) => Text('${day.date.day}'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    List<String> heard() => [
      for (final said in tester.takeAnnouncements()) said.message,
    ];
    arrow.requestFocus();
    await tester.pumpAndSettle();
    expect(heard(), isEmpty);
    days.requestFocus();
    await tester.pumpAndSettle();
    expect(heard(), [contains('30')]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(heard(), [contains('31')]);
    arrow.requestFocus();
    await tester.pumpAndSettle();
    expect(heard(), isEmpty);
  });
}

class _Tick extends StatefulWidget {
  const _Tick(this.value);

  final double value;

  @override
  State<_Tick> createState() => _TickState();
}

class _TickState extends State<_Tick> {
  late final double first = widget.value;

  @override
  void initState() {
    super.initState();
    first;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 2, height: 12);
}
