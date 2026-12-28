// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => AuroraApp(home: home),
    open: (context, builder) => showAuroraBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showAuroraBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => AuroraTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => AuroraApp(home: home),
    open: (context, rows) => showAuroraActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) AuroraSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showAuroraActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) AuroraSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
