// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => BacklitApp(home: home),
    open: (context, rows) => showBacklitActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) BacklitSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
