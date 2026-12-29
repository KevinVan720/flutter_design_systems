// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => ComicApp(home: home),
    open: (context, builder) => showComicBottomSheet<void>(
      context,
      builder: (context) => ComicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openAtFoot: (context, builder) => showComicBottomSheet<void>(
      context,
      dialogFrom: null,
      builder: (context) => ComicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: (controller, focus) => ComicTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => ComicApp(home: home),
    open: (context, rows) => showComicActionSheet<String>(
      context,
      title: const Text('Move to'),
      actions: [for (final row in rows) ComicSheetAction(row, value: row)],
    ),
    openAtFoot: (context, rows) => showComicActionSheet<String>(
      context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [for (final row in rows) ComicSheetAction(row, value: row)],
    ),
  );
}
