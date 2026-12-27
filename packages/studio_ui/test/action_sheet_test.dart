// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => StudioApp(home: home),
    open: (context, rows) => showStudioActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) StudioSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
