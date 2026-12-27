// RawTooltipSemantics: a control and its tooltip are one node, and a tooltip
// that repeats the control's name leaves it.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _key = ValueKey<String>('control');

Widget _tooltip(String? words, Widget child) => RawTooltipSemantics(
  child: RawTooltip(
    semanticsTooltip: words,
    tooltipBuilder: (context, animation) => Text('tip of $words'),
    child: RawTooltipFocusTrigger(child: child),
  ),
);

Widget _button(String? name, {Widget? child}) => RawButton(
  key: _key,
  semanticLabel: name,
  onPressed: () {},
  builder: (context, states, _) =>
      child ?? const SizedBox.square(dimension: 48),
);

SemanticsData _data(WidgetTester tester) =>
    tester.getSemantics(find.byKey(_key)).getSemanticsData();

void main() {
  Future<SemanticsData> heard(WidgetTester tester, Widget part) async {
    await tester.pumpWidget(harness(Center(child: part)));
    return _data(tester);
  }

  testWidgets("a tooltip that repeats the control's name is not heard", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final data = await heard(tester, _tooltip('Save', _button('Save')));
    expect(data.label, 'Save');
    expect(data.tooltip, isEmpty);
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('a tooltip with words of its own is heard with the control', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final data = await heard(
      tester,
      _tooltip('Copy the link', _button('Share')),
    );
    expect(data.label, 'Share');
    expect(data.tooltip, 'Copy the link');
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('a tooltip names a control that has no name', (tester) async {
    final handle = tester.ensureSemantics();
    final data = await heard(tester, _tooltip('Save', _button(null)));
    expect(data.label, isEmpty);
    expect(data.tooltip, 'Save');
    handle.dispose();
  });

  testWidgets('a name heard beside a count is not heard again', (tester) async {
    final handle = tester.ensureSemantics();
    final data = await heard(
      tester,
      _tooltip(
        'Inbox',
        _button(
          null,
          child: const Column(children: [Text('Inbox'), Text('3 unread')]),
        ),
      ),
    );
    expect(data.label, 'Inbox\n3 unread');
    expect(data.tooltip, isEmpty);
    handle.dispose();
  });

  testWidgets('a tooltip of the same words round another is heard once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final data = await heard(
      tester,
      _tooltip('Save', _tooltip('Save', _button('Save'))),
    );
    expect(data.label, 'Save');
    expect(data.tooltip, isEmpty);
    handle.dispose();
  });

  testWidgets('a name that changes alone brings the tooltip back', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final name = ValueNotifier('Play');
    addTearDown(name.dispose);
    final data = await heard(
      tester,
      _tooltip(
        'Play',
        ValueListenableBuilder(
          valueListenable: name,
          builder: (context, name, _) => _button(name),
        ),
      ),
    );
    expect((data.label, data.tooltip), ('Play', ''));
    name.value = 'Playing';
    await tester.pump();
    expect((_data(tester).label, _data(tester).tooltip), ('Playing', 'Play'));
    name.value = 'Play';
    await tester.pump();
    expect((_data(tester).label, _data(tester).tooltip), ('Play', ''));
    handle.dispose();
  });

  testWidgets('a control hears that a tooltip is round it alone', (
    tester,
  ) async {
    bool? round;
    Widget control() => Builder(
      builder: (context) {
        round = RawTooltipSemantics.isRound(context);
        return const SizedBox.square(dimension: 48);
      },
    );
    const beside = SizedBox.square(dimension: 48);
    for (final (part, answer) in [
      (_tooltip('Save', control()), true),
      (_tooltip('Save', Center(child: control())), true),
      (_tooltip('Save', Row(children: [control()])), true),
      (_tooltip('A card', Row(children: [control(), beside])), false),
      (_tooltip('A card', ListView(children: [control()])), false),
      (Row(children: [_tooltip('Save', control()), beside]), true),
      (control(), false),
    ]) {
      round = null;
      await tester.pumpWidget(harness(part));
      expect(round, answer, reason: '$part');
    }
  });

  testWidgets('a tooltip round a menu is round the key that opens it', (
    tester,
  ) async {
    bool? round;
    await tester.pumpWidget(
      harness(
        _tooltip(
          'More',
          RawPopover(
            anchorBuilder: (context, anchor) => Builder(
              builder: (context) {
                round = RawTooltipSemantics.isRound(context);
                return const SizedBox.square(dimension: 48);
              },
            ),
            overlayBuilder: (context, info) => const SizedBox(),
          ),
        ),
      ),
    );
    expect(round, isTrue);
  });
}
