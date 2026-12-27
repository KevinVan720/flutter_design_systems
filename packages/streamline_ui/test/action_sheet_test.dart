// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => StreamlineApp(home: home),
    open: (context, rows) => showStreamlineActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) StreamlineSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
