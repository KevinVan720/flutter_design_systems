// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => StreamlineApp(home: home),
    open: (context, builder) => showStreamlineBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showStreamlineBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => StreamlineTextField(
      label: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => StreamlineApp(home: home),
    open: (context, rows) => showStreamlineActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) StreamlineSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showStreamlineActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) StreamlineSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
