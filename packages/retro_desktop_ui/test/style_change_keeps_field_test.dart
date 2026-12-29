// A change of style while a field has the focus leaves the field in its place on the desk, plain or patterned: moved, it
// would lose the focus, and a phone its keyboard.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../example/lib/presets/presets.dart';

void main() {
  testWidgets('a field keeps its place in every style', (tester) async {
    final themes = [
      RetroDesktopThemeData.classic(Brightness.light),
      for (final preset in retroDesktopPresets)
        presetTheme(preset, Brightness.light),
      RetroDesktopThemeData.classic(Brightness.light),
    ];
    Widget app(RetroDesktopThemeData theme) => RetroDesktopApp(
      theme: theme,
      home: const RetroDesktopDesk(
        child: Center(
          child: SizedBox(
            width: 320,
            child: RetroDesktopTextField(labelText: 'Task'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(themes.first));
    final entry = find.byType(EditableText);
    await tester.tap(entry);
    await tester.enterText(entry, 'map');
    await tester.pumpAndSettle();
    final first = tester.state<EditableTextState>(entry);
    for (final theme in themes.skip(1)) {
      await tester.pumpWidget(app(theme));
      await tester.pumpAndSettle();
      expect(tester.state<EditableTextState>(entry), same(first));
      expect(first.widget.focusNode.hasFocus, isTrue);
      expect(first.widget.controller.text, 'map');
    }
  });
}
