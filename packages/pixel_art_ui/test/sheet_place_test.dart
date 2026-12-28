// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => PixelApp(home: home),
    open: (context, builder) => showPixelBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showPixelBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: (controller, focus) => PixelTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => PixelApp(home: home),
    open: (context, rows) => showPixelActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PixelSheetAction(Text(row), onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showPixelActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PixelSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
