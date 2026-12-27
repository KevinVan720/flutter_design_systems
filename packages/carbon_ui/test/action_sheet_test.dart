// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => CarbonApp(home: home),
    open: (context, rows) => showCarbonActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CarbonSheetAction(label: row, value: row),
      ],
    ),
  );
}
