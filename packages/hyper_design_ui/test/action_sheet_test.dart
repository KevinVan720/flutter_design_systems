// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => HyperApp(home: home),
    open: (context, rows) => showHyperActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) HyperSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
