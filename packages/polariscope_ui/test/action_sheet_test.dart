// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => PolariscopeApp(home: home),
    open: (context, rows) => showPolariscopeActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PolariscopeSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
