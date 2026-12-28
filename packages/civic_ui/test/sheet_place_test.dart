// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => CivicApp(home: home),
    open: (context, builder) => showCivicBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showCivicBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => CivicTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => CivicApp(home: home),
    open: (context, rows) => showCivicActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CivicActionSheetAction(label: row, value: row),
      ],
    ),
    openAtFoot: (context, rows) => showCivicActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CivicActionSheetAction(label: row, value: row),
      ],
    ),
  );
}
