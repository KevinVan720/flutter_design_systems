// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => BacklitApp(home: home),
    open: (context, builder) => showBacklitBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showBacklitBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => BacklitTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => BacklitApp(home: home),
    open: (context, rows) => showBacklitActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) BacklitSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showBacklitActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) BacklitSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
