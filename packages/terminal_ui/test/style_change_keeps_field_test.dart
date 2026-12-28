// A change of style while a field has the focus leaves the field on its node: on
// the web a new node is a new input, which a screen reader's user finds empty.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../example/lib/presets/presets.dart';

void main() {
  final fields = <String, Widget>{
    'a field': const TermTextField(labelText: 'Task'),
    'a field on one line': const TermTextField.inline(labelText: 'Task'),
    'a field of some lines': const TermTextField(labelText: 'Note', lines: 3),
  };
  int node() => find.semantics
      .byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().flagsCollection.isTextField,
      )
      .evaluate()
      .single
      .id;

  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name keeps its node in every style', (tester) async {
      final semantics = tester.ensureSemantics();
      final themes = [
        TermThemeData.of(Brightness.light),
        for (final preset in termStylePresets) preset.theme(Brightness.light),
        TermThemeData.of(Brightness.light),
      ];
      Widget app(TermThemeData theme) => TermApp(
        theme: theme,
        home: Center(child: SizedBox(width: 480, child: field)),
      );
      await tester.pumpWidget(app(themes.first));
      final entry = find.byType(EditableText);
      await tester.tap(entry);
      await tester.enterText(entry, 'map');
      await tester.pumpAndSettle();
      final editable = tester.widget<EditableText>(entry);
      final first = node();
      for (final theme in themes.skip(1)) {
        await tester.pumpWidget(app(theme));
        await tester.pumpAndSettle();
        expect(node(), first);
        expect(editable.focusNode.hasFocus, isTrue);
        expect(editable.controller.text, 'map');
      }
      semantics.dispose();
    });
  }
}
