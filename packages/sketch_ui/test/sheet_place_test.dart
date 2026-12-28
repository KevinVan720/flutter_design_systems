// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => SketchApp(home: home),
    open: (context, builder) => showSketchBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showSketchBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => SketchTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => SketchApp(home: home),
    open: (context, rows) => showSketchActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SketchSheetAction(label: row, value: row),
      ],
    ),
    openAtFoot: (context, rows) => showSketchActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SketchSheetAction(label: row, value: row),
      ],
    ),
  );
}
