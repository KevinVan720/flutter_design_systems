// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => LacquerApp(home: home),
    open: (context, rows) => showLacquerActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          LacquerSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
