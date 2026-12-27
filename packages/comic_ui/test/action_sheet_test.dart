// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => ComicApp(home: home),
    open: (context, rows) => showComicActionSheet<String>(
      context,
      title: const Text('Move to'),
      actions: [for (final row in rows) ComicSheetAction(row, value: row)],
    ),
  );
}
