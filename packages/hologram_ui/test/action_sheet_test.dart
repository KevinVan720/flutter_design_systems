// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => HologramApp(home: home),
    open: (context, rows) => showHologramActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
