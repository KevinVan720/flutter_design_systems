// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => CivicApp(home: home),
    open: (context, rows) => showCivicActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CivicActionSheetAction(label: row, value: row),
      ],
    ),
  );
}
