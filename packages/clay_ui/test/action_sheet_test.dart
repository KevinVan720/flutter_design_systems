// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => ClayApp(home: home),
    open: (context, rows) => showClayActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) ClaySheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
