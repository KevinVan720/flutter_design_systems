// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => GlossApp(home: home),
    open: (context, builder) => showGlossSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showGlossSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => GlossTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => GlossApp(home: home),
    open: (context, rows) => showGlossActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) GlossSheetAction(label: Text(row), value: row),
      ],
    ),
    openAtFoot: (context, rows) => showGlossActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) GlossSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
