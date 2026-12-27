// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => SketchApp(home: home),
    open: (context, rows) => showSketchActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SketchSheetAction(label: row, value: row),
      ],
    ),
  );
}
