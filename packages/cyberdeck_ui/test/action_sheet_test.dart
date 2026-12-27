// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => CyberdeckApp(home: home),
    open: (context, rows) => showCyberdeckActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          CyberdeckActionSheetItem(label: Text(row), onPressed: () {}),
      ],
    ),
    // Its way out is the title's close button.
    cancel: 'Close',
  );
}
