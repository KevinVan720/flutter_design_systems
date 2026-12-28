// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => StudioApp(home: home),
    open: (context, builder) => showStudioBottomSheet<void>(
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openAtFoot: (context, builder) => showStudioBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: 'New task',
      builder: builder,
    ),
    field: (controller, focus) => StudioTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => StudioApp(home: home),
    open: (context, rows) => showStudioActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) StudioSheetAction(label: Text(row), value: row),
      ],
    ),
    openAtFoot: (context, rows) => showStudioActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) StudioSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
