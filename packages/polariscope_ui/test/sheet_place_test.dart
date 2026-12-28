// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => PolariscopeApp(home: home),
    open: (context, builder) => showPolariscopeBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showPolariscopeBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => PolariscopeTextField(
      label: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => PolariscopeApp(home: home),
    open: (context, rows) => showPolariscopeActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PolariscopeSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showPolariscopeActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PolariscopeSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
