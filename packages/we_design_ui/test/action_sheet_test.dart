// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => WeApp(home: home),
    open: (context, rows) => showWeActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) WeSheetAction(row, onPressed: () {})],
    ),
  );
}
