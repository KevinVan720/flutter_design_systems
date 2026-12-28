// Groups of controls on a line of text, and what in them keeps its state.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Counted extends StatefulWidget {
  const _Counted({super.key});

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  static int _made = 0;
  final int number = ++_made;

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 40);
}

int _number(WidgetTester tester) =>
    tester.state<_CountedState>(find.byType(_Counted)).number;

void main() {
  const tall = Padding(
    padding: EdgeInsets.only(top: 20, bottom: 6),
    child: Text('One'),
  );
  final groups = <String, Widget Function(Axis direction)>{
    'RawChipGroup': (direction) =>
        RawChipGroup(direction: direction, children: const [tall, Text('Two')]),
    'RawToolbarOverflow': (direction) => RawToolbarOverflow(
      direction: direction,
      overflowBuilder: (_, _) => const SizedBox(),
      children: const [tall, Text('Two')],
    ),
    // Side by side, and stacked.
    'RawActionBar': (direction) => SizedBox(
      width: direction == Axis.horizontal ? 300 : 40,
      child: const RawActionBar(children: [tall, Text('Two')]),
    ),
    'RawAnimatedRows': (_) => RawAnimatedRows<Widget>(
      items: const [tall, Text('Two')],
      itemBuilder: (_, item) => item,
      transitionBuilder: (_, _, child) => child,
    ),
  };
  for (final MapEntry(key: name, value: group) in groups.entries) {
    for (final direction in Axis.values) {
      testWidgets('$name stands on the line of a text, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          harness(
            Center(
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [const Text('Tags'), group(direction)],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        // The highest line of text in it, as a Wrap's.
        final highest = [
          for (final text in ['One', 'Two'])
            tester.getTopLeft(find.text(text)).dy,
        ].reduce((a, b) => a < b ? a : b);
        expect(tester.getTopLeft(find.text('Tags')).dy, highest);
      });
    }
  }

  testWidgets('RawToolbarOverflow: a tool with a key keeps its state as one '
      'comes before it', (tester) async {
    Widget tools({required bool more}) => harness(
      SizedBox(
        width: 400,
        child: RawToolbarOverflow(
          overflowBuilder: (_, _) => const SizedBox(),
          children: [
            if (more) const SizedBox(key: ValueKey('new'), width: 40),
            const _Counted(key: ValueKey('b')),
          ],
        ),
      ),
    );
    await tester.pumpWidget(tools(more: false));
    final first = _number(tester);
    await tester.pumpWidget(tools(more: true));
    expect(_number(tester), first);
    await tester.pumpWidget(tools(more: false));
    expect(_number(tester), first);
  });

  testWidgets('RawButton: what is in it keeps its state as its semantics and '
      'keys change', (tester) async {
    Widget button({
      String? label,
      String? value,
      bool exclude = false,
      bool merge = true,
      Size minimum = Size.zero,
      FocusOnKeyEventCallback? onKeyEvent,
    }) => harness(
      Center(
        child: RawButton(
          onPressed: () {},
          semanticLabel: label,
          semanticValue: value,
          excludeSemantics: exclude,
          mergeSemantics: merge,
          minimumSize: minimum,
          onKeyEvent: onKeyEvent,
          builder: (_, _, child) => child!,
          child: const _Counted(),
        ),
      ),
    );
    await tester.pumpWidget(button());
    final first = _number(tester);
    for (final next in [
      button(label: 'Play'),
      button(),
      button(value: 'On'),
      button(label: 'Play', exclude: true),
      button(merge: false),
      button(minimum: const Size.square(48)),
      button(onKeyEvent: (_, _) => KeyEventResult.ignored),
      button(),
    ]) {
      await tester.pumpWidget(next);
      expect(_number(tester), first);
    }
  });
}
