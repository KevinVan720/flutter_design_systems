// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => KeycapApp(home: home),
    open: (context, rows) => showKeycapActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) KeycapSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
