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
