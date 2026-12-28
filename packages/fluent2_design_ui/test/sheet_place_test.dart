// Where an action sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testActionSheetPlace(
    app: (home) => Fluent2App(home: home),
    open: (context, rows) => showFluent2ActionSheet<String>(
      context,
      title: 'Move to',
      actions: [for (final row in rows) Fluent2ActionSheetAction(row, row)],
    ),
    openAtFoot: (context, rows) => showFluent2ActionSheet<String>(
      context,
      dialogFrom: null,
      title: 'Move to',
      actions: [for (final row in rows) Fluent2ActionSheetAction(row, row)],
    ),
  );
}
