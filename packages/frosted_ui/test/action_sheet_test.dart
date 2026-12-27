// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => FrostedApp(home: home),
    open: (context, rows) => showFrostedActionSheet<String>(
      context,
      builder: (_) => FrostedActionSheet<String>(
        title: const Text('Move to'),
        actions: [
          for (final row in rows)
            FrostedActionSheetAction(Text(row), value: row),
        ],
      ),
    ),
  );
}
