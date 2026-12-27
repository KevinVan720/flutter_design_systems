// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => GlossApp(home: home),
    open: (context, rows) => showGlossActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) GlossSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
