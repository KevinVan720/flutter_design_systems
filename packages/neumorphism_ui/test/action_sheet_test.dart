// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => NeumorphicApp(home: home),
    open: (context, rows) => showNeumorphicActionSheet<String>(
      context,
      title: 'Move to',
      actions: [
        for (final row in rows)
          NeumorphicActionSheetAction(row, label: Text(row)),
      ],
    ),
  );
}
