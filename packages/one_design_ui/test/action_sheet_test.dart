// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => OneApp(home: home),
    open: (context, rows) => showOneActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) OneSheetAction(row, onPressed: () {})],
    ),
  );
}
