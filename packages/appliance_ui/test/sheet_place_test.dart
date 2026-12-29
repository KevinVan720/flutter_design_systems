// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => ApplianceApp(home: home),
    open: (context, builder) => showApplianceBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showApplianceBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => ApplianceTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => ApplianceApp(home: home),
    open: (context, rows) => showApplianceActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          ApplianceSheetAction(Text(row), onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showApplianceActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          ApplianceSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
