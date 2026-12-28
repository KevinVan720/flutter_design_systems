// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => MinimalApp(home: home),
    open: (context, builder) => showMinimalBottomSheet<void>(
      context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showMinimalBottomSheet<void>(
      context,
      dialogFrom: null,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => MinimalTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => MinimalApp(home: home),
    open: (context, rows) => showMinimalActionSheet(
      context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          MinimalActionSheetAction(Text(row), onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showMinimalActionSheet(
      context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          MinimalActionSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
