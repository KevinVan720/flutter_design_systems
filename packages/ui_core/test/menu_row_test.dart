// A menu of a design system's own, rows of RawMenuRow in a RawPopover: the
// pointer and the arrow keys have one place in it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _actions = ['Rename', 'Share', 'Archive', 'Delete'];
const _button = ValueKey('button');

// Each row's states, as last painted.
final Map<String, Set<WidgetState>> _seen = {};
final List<String> _ran = [];

Widget _menu({bool follows = true}) => harness(
  Align(
    alignment: Alignment.topCenter,
    child: RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: 'More',
      anchorBuilder: (context, anchor) => RawButton(
        key: _button,
        onPressed: anchor.toggle,
        builder: (context, states, _) => const SizedBox(width: 80, height: 40),
      ),
      overlayBuilder: (context, info) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in _actions)
            RawMenuRow(
              highlightFollowsPointer: follows,
              semanticLabel: action,
              onPressed: action == 'Archive'
                  ? null
                  : () {
                      info.closeFor(RawOpenChangeReason.itemPress);
                      _ran.add(action);
                    },
              builder: (context, states) {
                _seen[action] = states;
                return SizedBox(width: 160, height: 40, child: Text(action));
              },
            ),
        ],
      ),
    ),
  ),
);

Map<String, WidgetState> _lit() => {
  for (final action in _actions)
    for (final state in [WidgetState.hovered, WidgetState.focused])
      if (_seen[action]!.contains(state)) action: state,
};

void main() {
  setUp(() {
    _seen.clear();
    _ran.clear();
  });

  Future<TestGesture> mouse(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    return mouse;
  }

  Future<void> over(WidgetTester tester, TestGesture mouse, String row) async {
    await mouse.moveTo(tester.getCenter(find.text(row)));
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('one row is lit, where the pointer or the keys moved last', (
    tester,
  ) async {
    final pointer = await mouse(tester);
    await tester.pumpWidget(_menu());
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    expect(_lit(), isEmpty, reason: 'opened with a press');
    await over(tester, pointer, 'Delete');
    expect(_lit(), {'Delete': WidgetState.hovered});
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(_lit(), {'Share': WidgetState.focused}, reason: 'Archive is off');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(_lit(), {'Rename': WidgetState.focused});
    await over(tester, pointer, 'Share');
    expect(_lit(), {'Share': WidgetState.hovered});
    await over(tester, pointer, 'Archive');
    expect(_lit(), isEmpty, reason: 'on a row that is off');
    await over(tester, pointer, 'Share');
    await pointer.moveTo(const Offset(1, 1));
    await tester.pump();
    expect(_lit(), isEmpty, reason: 'the pointer left the menu');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(_ran, ['Rename']);
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('a row that a finger holds takes the place from the keys', (
    tester,
  ) async {
    await tester.pumpWidget(_menu());
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_lit(), {'Rename': WidgetState.focused});
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Delete')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_seen['Delete'], contains(WidgetState.pressed));
    expect(_lit(), {'Delete': WidgetState.hovered});
    await finger.up();
    await tester.pumpAndSettle();
    expect(_ran, ['Delete']);
  });

  testWidgets('without a label a screen reader hears the words in it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        RawMenuRow(
          onPressed: () {},
          builder: (context, states) => const Text('Rename'),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawMenuRow)),
      isSemantics(label: 'Rename', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets(
    'with highlightFollowsPointer false each row has its own states',
    (tester) async {
      final pointer = await mouse(tester);
      await tester.pumpWidget(_menu(follows: false));
      await tester.tap(find.byKey(_button));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowDown);
      await over(tester, pointer, 'Delete');
      expect(_lit(), {
        'Rename': WidgetState.focused,
        'Delete': WidgetState.hovered,
      });
    },
  );
}
