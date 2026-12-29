// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => CarbonApp(home: home),
    open: (context, builder) => showCarbonBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showCarbonBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => CarbonTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => CarbonApp(home: home),
    open: (context, rows) => showCarbonActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CarbonSheetAction(label: row, value: row),
      ],
    ),
    openAtFoot: (context, rows) => showCarbonActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CarbonSheetAction(label: row, value: row),
      ],
    ),
  );
}
