// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => HologramApp(home: home),
    open: (context, builder) => showHologramBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showHologramBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => HologramTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => HologramApp(home: home),
    open: (context, rows) => showHologramActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showHologramActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
