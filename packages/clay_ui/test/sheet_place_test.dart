// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => ClayApp(home: home),
    open: (context, builder) => showClayBottomSheet<void>(
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openAtFoot: (context, builder) => showClayBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: 'New task',
      builder: builder,
    ),
    field: (controller, focus) => ClayTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => ClayApp(home: home),
    open: (context, rows) => showClayActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) ClaySheetAction(label: Text(row), value: row),
      ],
    ),
    openAtFoot: (context, rows) => showClayActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) ClaySheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
