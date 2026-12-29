// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => LacquerApp(home: home),
    open: (context, builder) => showLacquerBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showLacquerBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => LacquerTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => LacquerApp(home: home),
    open: (context, rows) => showLacquerActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          LacquerSheetAction(label: Text(row), value: row),
      ],
    ),
    openAtFoot: (context, rows) => showLacquerActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          LacquerSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
