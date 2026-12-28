// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => OneApp(home: home),
    open: (context, builder) => showOneBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showOneBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => OneTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => OneApp(home: home),
    open: (context, rows) => showOneActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) OneSheetAction(row, onPressed: () {})],
    ),
    openAtFoot: (context, rows) => showOneActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) OneSheetAction(row, onPressed: () {})],
    ),
  );
}
