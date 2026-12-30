// focusedByKeysOnly in the lists that a field keeps: an option is focused only
// where a key moved the highlight, and says so in the states a select's options
// have.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _fruit = ['Apple', 'Apricot', 'Banana', 'Blueberry', 'Cherry'];
const _fieldKey = ValueKey('field');

// Each option's states, as last painted.
final Map<String, Set<WidgetState>> _seen = {};

Widget _option(String option, Set<WidgetState> states) {
  _seen[option] = states;
  return SizedBox(key: ValueKey('option $option'), height: 40);
}

Widget _field(RawComboboxField field) => plainField(
  key: _fieldKey,
  controller: field.controller,
  focusNode: field.focusNode,
  onSubmitted: field.submit,
);

Widget _page(Widget child) => harness(
  Align(
    alignment: Alignment.topCenter,
    child: Padding(padding: const EdgeInsets.only(top: 40), child: child),
  ),
);

Widget _combobox({
  String? value,
  bool keysOnly = true,
  bool follows = true,
  RawSelectOpenPlace openPlace = RawSelectOpenPlace.chosenNotHighlighted,
  ValueChanged<String>? onSelected,
}) => _page(
  RawCombobox<String>(
    options: _fruit,
    value: value,
    highlightFollowsPointer: follows,
    focusedByKeysOnly: keysOnly,
    pointerOpenPlace: openPlace,
    onSelected: onSelected,
    semanticLabel: 'Fruit',
    fieldBuilder: (context, field) => _field(field),
    optionBuilder: (context, option, states) => _option(option, states),
  ),
);

Widget _tagInput({bool keysOnly = true}) => _page(
  RawTagInput<String>(
    values: const [],
    options: _fruit,
    highlightFollowsPointer: true,
    focusedByKeysOnly: keysOnly,
    onChanged: (_) {},
    semanticLabel: 'Fruit',
    fieldBuilder: (context, field) => _field(field),
    optionBuilder: (context, option, states) => _option(option, states),
    tagBuilder: (context, value, tag) => Text(value),
  ),
);

Widget _mentions(RawMentionsController text, {bool keysOnly = true}) => _page(
  SizedBox(
    width: 300,
    child: RawMentions(
      triggers: [
        RawMentionTrigger(
          '@',
          label: 'Fruit',
          options: [for (final f in _fruit) RawMentionOption('@$f', title: f)],
        ),
      ],
      highlightFollowsPointer: true,
      focusedByKeysOnly: keysOnly,
      optionBuilder: (context, option, states) => _option(option.title, states),
      pieceStyle: (_) => const TextStyle(fontSize: 14),
      child: RawTextField(key: _fieldKey, controller: text),
    ),
  ),
);

Widget _palette({bool keysOnly = true, ValueChanged<RawCommand>? onSelected}) =>
    _page(
      RawCommandPalette(
        commands: [for (final f in _fruit) RawCommand(label: f)],
        focusedByKeysOnly: keysOnly,
        onSelected: onSelected ?? (_) {},
        semanticLabel: 'Fruit',
        fieldBuilder: (context, field) => _field(field),
        itemBuilder: (context, command, states) =>
            _option(command.label, states),
      ),
    );

Finder _row(String option) => find.byKey(ValueKey('option $option'));

// What the options on the screen are marked with, for the three states that a
// list tells its rows apart by.
Map<String, Set<WidgetState>> _marks() => {
  for (final o in _fruit)
    if (_row(o).evaluate().isNotEmpty)
      if (_seen[o]!.intersection(const {
            WidgetState.selected,
            WidgetState.focused,
            WidgetState.hovered,
          })
          case final marks when marks.isNotEmpty)
        o: marks,
};

const _chosen = {WidgetState.selected};
const _quiet = {WidgetState.hovered};
const _byKey = {WidgetState.focused};

void main() {
  setUp(_seen.clear);

  // A mouse that waits beside the list.
  Future<TestGesture> mouse(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    return mouse;
  }

  Future<void> over(WidgetTester tester, TestGesture mouse, String o) async {
    await mouse.moveTo(tester.getCenter(_row(o)));
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Future<void> openByPress(WidgetTester tester) async {
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
  }

  testWidgets('opened with a press, a combobox marks its value alone; an arrow '
      'key focuses the next option, the pointer makes it hovered', (
    tester,
  ) async {
    final pointer = await mouse(tester);
    await tester.pumpWidget(_combobox(value: 'Banana'));
    await openByPress(tester);
    expect(_marks(), {'Banana': _chosen});
    await over(tester, pointer, 'Apricot');
    expect(_marks(), {'Apricot': _quiet, 'Banana': _chosen});
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {
      'Banana': {..._chosen, ..._byKey},
    });
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {'Banana': _chosen, 'Blueberry': _byKey});
    await over(tester, pointer, 'Blueberry');
    expect(_marks(), {
      'Banana': _chosen,
      'Blueberry': _quiet,
    }, reason: 'the pointer moves on the option that the keys are on');
    await over(tester, pointer, 'Banana');
    expect(_marks(), {
      'Banana': {..._chosen, ..._quiet},
    });
  });

  testWidgets(
    'with RawSelectOpenPlace.chosen the value is the pointer\'s place '
    'as the list opens',
    (tester) async {
      await tester.pumpWidget(
        _combobox(value: 'Banana', openPlace: RawSelectOpenPlace.chosen),
      );
      await openByPress(tester);
      expect(_marks(), {
        'Banana': {..._chosen, ..._quiet},
      });
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_marks(), {'Banana': _chosen, 'Blueberry': _byKey});
    },
  );

  testWidgets(
    'with no value the first option is hovered, and Return takes it',
    (tester) async {
      String? taken;
      await tester.pumpWidget(_combobox(onSelected: (o) => taken = o));
      await openByPress(tester);
      expect(_marks(), {'Apple': _quiet});
      await press(tester, LogicalKeyboardKey.enter);
      expect(taken, 'Apple');
    },
  );

  testWidgets('an arrow key that opens the list has moved the highlight', (
    tester,
  ) async {
    await tester.pumpWidget(_combobox(value: 'Banana'));
    await openByPress(tester);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_row('Apple'), findsNothing);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_marks(), {
      'Banana': {..._chosen, ..._byKey},
    });
    // The next press opens it as any press does.
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(_marks(), isEmpty);
    await openByPress(tester);
    expect(_marks(), {'Banana': _chosen});
  });

  testWidgets('typing that changes the list leaves its first option hovered, '
      'and Return takes it', (tester) async {
    String? taken;
    await tester.pumpWidget(_combobox(onSelected: (o) => taken = o));
    await openByPress(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {'Apricot': _byKey});
    await tester.enterText(find.byType(EditableText), 'b');
    await tester.pumpAndSettle();
    expect(_marks(), {'Banana': _quiet});
    await press(tester, LogicalKeyboardKey.enter);
    expect(taken, 'Banana');
  });

  testWidgets('typing that opens the list anew marks what Return takes, the '
      'value too', (tester) async {
    String? took;
    await tester.pumpWidget(
      _combobox(value: 'Cherry', onSelected: (o) => took = o),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    await tester.tap(_row('Cherry'));
    await tester.pumpAndSettle();
    expect(_row('Cherry'), findsNothing);
    took = null;
    await tester.enterText(find.byKey(_fieldKey), 'Cherr');
    await tester.pumpAndSettle();
    expect(_marks(), {
      'Cherry': {..._chosen, ..._quiet},
    });
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(took, 'Cherry');
  });

  testWidgets('with two places the pointer\'s option is hovered beside it', (
    tester,
  ) async {
    final pointer = await mouse(tester);
    await tester.pumpWidget(_combobox(value: 'Banana', follows: false));
    await openByPress(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await over(tester, pointer, 'Apple');
    expect(_marks(), {'Apple': _quiet, 'Banana': _chosen, 'Blueberry': _byKey});
  });

  testWidgets('a tag input\'s suggestions', (tester) async {
    final pointer = await mouse(tester);
    await tester.pumpWidget(_tagInput());
    await openByPress(tester);
    await tester.enterText(find.byType(EditableText), 'b');
    await tester.pumpAndSettle();
    expect(_marks(), {'Banana': _quiet});
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {'Blueberry': _byKey});
    await over(tester, pointer, 'Banana');
    expect(_marks(), {'Banana': _quiet});
  });

  testWidgets('the list at a mention\'s sign', (tester) async {
    final text = RawMentionsController();
    addTearDown(text.dispose);
    final pointer = await mouse(tester);
    await tester.pumpWidget(_mentions(text));
    await tester.enterText(find.byType(EditableText), '@');
    await tester.pumpAndSettle();
    expect(_marks(), {'Apple': _quiet});
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {'Apricot': _byKey});
    await over(tester, pointer, 'Cherry');
    expect(_marks(), {'Cherry': _quiet});
    await tester.enterText(find.byType(EditableText), '@b');
    await tester.pumpAndSettle();
    expect(_marks(), {'Banana': _quiet});
  });

  testWidgets('a command palette', (tester) async {
    RawCommand? ran;
    final pointer = await mouse(tester);
    await tester.pumpWidget(_palette(onSelected: (c) => ran = c));
    await tester.pumpAndSettle();
    expect(_marks(), {'Apple': _quiet});
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(), {'Apricot': _byKey});
    await over(tester, pointer, 'Apricot');
    expect(_marks(), {'Apricot': _quiet});
    await over(tester, pointer, 'Cherry');
    expect(_marks(), {'Cherry': _quiet});
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(_marks(), {
      'Blueberry': _byKey,
    }, reason: 'the pointer rests on Cherry, which is no place of its own');
    await tester.enterText(find.byType(EditableText), 'b');
    await tester.pumpAndSettle();
    expect(_marks(), {'Banana': _quiet});
    await press(tester, LogicalKeyboardKey.enter);
    expect(ran?.label, 'Banana');
  });

  testWidgets('a row that a finger holds takes the highlight', (tester) async {
    await tester.pumpWidget(_combobox());
    await openByPress(tester);
    expect(_marks(), {'Apple': _quiet});
    var finger = await tester.startGesture(tester.getCenter(_row('Cherry')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_seen['Cherry'], contains(WidgetState.pressed));
    expect(_marks(), {'Cherry': _quiet});
    await finger.cancel();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_palette());
    await tester.pumpAndSettle();
    finger = await tester.startGesture(tester.getCenter(_row('Cherry')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_marks(), {'Cherry': _quiet});
    await finger.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('off, the highlighted option is focused from the start', (
    tester,
  ) async {
    await tester.pumpWidget(_combobox(value: 'Banana', keysOnly: false));
    await openByPress(tester);
    expect(_marks(), {
      'Banana': {..._chosen, ..._byKey},
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_palette(keysOnly: false));
    await tester.pumpAndSettle();
    expect(_marks(), {'Apple': _byKey});
  });

  testWidgets('a screen reader hears the same with it and without', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final text = RawMentionsController();
    addTearDown(text.dispose);

    // Every node and announcement, through opening, an arrow and typing.
    Future<List<String>> heard(
      Widget page, {
      required String first,
      required String then,
    }) async {
      final heard = <String>[];
      void nodes() {
        void visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          heard.add(
            '${data.label}|${data.value}|${data.flagsCollection}|'
            '${data.actions}',
          );
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        heard.addAll(tester.takeAnnouncements().map((a) => a.message));
      }

      text.clear();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(page);
      await openByPress(tester);
      if (first.isNotEmpty) {
        await tester.enterText(find.byType(EditableText), first);
        await tester.pumpAndSettle();
      }
      nodes();
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pump();
      nodes();
      await tester.enterText(find.byType(EditableText), then);
      await tester.pumpAndSettle();
      nodes();
      return heard;
    }

    for (final (name, first, page) in [
      ('combobox', '', (bool on) => _combobox(value: 'Banana', keysOnly: on)),
      ('tag input', '', (bool on) => _tagInput(keysOnly: on)),
      ('mentions', '@', (bool on) => _mentions(text, keysOnly: on)),
      ('palette', '', (bool on) => _palette(keysOnly: on)),
    ]) {
      final then = '${first}b';
      final off = await heard(page(false), first: first, then: then);
      expect(off, isNotEmpty);
      expect(
        await heard(page(true), first: first, then: then),
        off,
        reason: name,
      );
    }
    semantics.dispose();
  });
}
