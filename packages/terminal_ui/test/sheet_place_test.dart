// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => TermApp(home: home),
    open: (context, builder) => showTermSheet<void>(
      context: context,
      builder: (context) =>
          TermSheet(title: const Text('New task'), child: builder(context)),
    ),
    openAtFoot: (context, builder) => showTermSheet<void>(
      dialogFrom: null,
      context: context,
      builder: (context) =>
          TermSheet(title: const Text('New task'), child: builder(context)),
    ),
    field: (controller, focus) => TermTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => TermApp(home: home),
    open: (context, rows) => showTermActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) TermSheetAction(label: Text(row), value: row),
      ],
    ),
    openAtFoot: (context, rows) => showTermActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) TermSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
