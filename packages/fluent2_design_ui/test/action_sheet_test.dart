// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => Fluent2App(home: home),
    open: (context, rows) => showFluent2ActionSheet<String>(
      context,
      title: 'Move to',
      actions: [for (final row in rows) Fluent2ActionSheetAction(row, row)],
    ),
  );

  testMenuSheet(
    app: (home) => Fluent2App(home: home),
    control: (rows) => Fluent2Select<String>(
      value: null,
      semanticLabel: 'Move to',
      options: [for (final row in rows) Fluent2Option(row, row)],
      onChanged: (_) {},
    ),
  );
}
