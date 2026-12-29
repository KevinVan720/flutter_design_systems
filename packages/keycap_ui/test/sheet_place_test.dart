// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => KeycapApp(home: home),
    open: (context, builder) => showKeycapBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showKeycapBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => KeycapTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => KeycapApp(home: home),
    open: (context, rows) => showKeycapActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) KeycapSheetAction(Text(row), onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showKeycapActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) KeycapSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
