// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => NothingApp(home: home),
    open: (context, rows) => showNothingActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) NothingSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
