// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => BrutalApp(home: home),
    open: (context, rows) => showBrutalActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) BrutalSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
