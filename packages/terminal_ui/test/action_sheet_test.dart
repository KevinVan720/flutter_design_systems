// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => TermApp(home: home),
    open: (context, rows) => showTermActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) TermSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
