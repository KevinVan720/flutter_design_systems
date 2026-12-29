// Where an action sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testActionSheetPlace(
    app: (home) => HyperApp(home: home),
    open: (context, rows) => showHyperActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) HyperSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showHyperActionSheet(
      context: context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) HyperSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
