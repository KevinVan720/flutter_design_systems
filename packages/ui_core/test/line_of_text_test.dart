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
  });}
