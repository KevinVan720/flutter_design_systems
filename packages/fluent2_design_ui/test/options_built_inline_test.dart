// A page that builds its options in its build method hands over new ones each
// time it builds, as it does when the field takes the focus. The chosen one
// keeps its tick and the keys start on it, so Enter on a list just opened
// changes nothing; a multi-select doesn't offer what it already holds.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2OptionSurface;

const _projects = ['Open studio', 'Field guide', 'Workshop series'];

/// New options at every call, each with a glyph of its own.
List<Fluent2Option<String>> _inline() => [
  for (final p in _projects)
    Fluent2Option(
      p,
      p,
      icon: Fluent2Icon(Fluent2Icons.people, key: UniqueKey()),
    ),
];

/// The words of the list's rows that [test] picks.
List<String> _rows(
  WidgetTester tester, [
  bool Function(Fluent2OptionSurface)? test,
]) => [
  for (final row in tester.widgetList<Fluent2OptionSurface>(
    find.byType(Fluent2OptionSurface),
  ))
    if (test == null || test(row)) row.label,
];

/// Shows what [field] builds, again whenever [focus] comes or goes.
Future<void> _page(
  WidgetTester tester,
  FocusNode focus,
  Widget Function(StateSetter set) field,
) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      brightness: Brightness.light,
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: ListenableBuilder(
            listenable: focus,
            builder: (context, _) =>
                StatefulBuilder(builder: (context, set) => field(set)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final keys in [false, true]) {
    testWidgets('a combobox opened by ${keys ? 'the keyboard' : 'a press'} '
        'ticks the chosen option, and Enter keeps it', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      var value = 'Field guide';
      final heard = <String>[];
      await _page(
        tester,
        focus,
        (set) => Fluent2Combobox<String>(
          semanticLabel: 'Project',
          focusNode: focus,
          value: value,
          options: _inline(),
          onChanged: (v) {
            heard.add(v);
            set(() => value = v);
          },
        ),
      );
      if (keys) {
        focus.requestFocus();
        await tester.pumpAndSettle();
        if (_rows(tester).isEmpty) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        }
      } else {
        await tester.tap(find.byIcon(Fluent2Icons.chevronDown));
      }
      await tester.pumpAndSettle();
      expect(_rows(tester), _projects);
      expect(_rows(tester, (row) => row.selected), ['Field guide']);
      expect(_rows(tester, (row) => row.states.contains(WidgetState.focused)), [
        'Field guide',
      ], reason: 'the option Enter takes');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(heard, isEmpty);
      expect(value, 'Field guide');
    });
  }

  testWidgets('a combobox says the new name of its chosen option', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var name = 'Field guide';
    late StateSetter rename;
    await _page(tester, focus, (set) {
      rename = set;
      return Fluent2Combobox<int>(
        semanticLabel: 'Project',
        focusNode: focus,
        value: 1,
        options: [
          const Fluent2Option(0, 'Open studio'),
          Fluent2Option(1, name),
        ],
        onChanged: (_) {},
      );
    });
    expect(find.text('Field guide'), findsOneWidget);
    rename(() => name = 'Pocket guide');
    await tester.pumpAndSettle();
    expect(find.text('Pocket guide'), findsOneWidget);
  });

  testWidgets('a multi-select offers only what it does not hold', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var selected = ['Field guide'];
    await _page(
      tester,
      focus,
      (set) => Fluent2MultiSelect<String>(
        semanticLabel: 'Projects',
        focusNode: focus,
        selected: selected,
        options: _inline(),
        onChanged: (v) => set(() => selected = v),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    if (_rows(tester).isEmpty) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(_rows(tester), ['Open studio', 'Workshop series']);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(selected, ['Field guide', 'Open studio']);
    if (_rows(tester).isEmpty) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(_rows(tester), ['Workshop series']);
  });
}
