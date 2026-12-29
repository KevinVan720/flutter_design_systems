// Where an action sheet stands: in the middle of a wide window, at the foot of a
// phone's.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testActionSheetPlace(
    app: (home) => AntApp(home: home),
    open: (context, rows) => showAntActionSheet(
      context: context,
      extra: const Text('Move to'),
      actions: [for (final row in rows) AntAction(row, onPressed: () {})],
    ),
    openAtFoot: (context, rows) => showAntActionSheet(
      context: context,
      extra: const Text('Move to'),
      dialogFrom: null,
      actions: [for (final row in rows) AntAction(row, onPressed: () {})],
    ),
  );
}
