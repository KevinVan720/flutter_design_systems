// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => ApplianceApp(home: home),
    open: (context, rows) => showApplianceActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          ApplianceSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
