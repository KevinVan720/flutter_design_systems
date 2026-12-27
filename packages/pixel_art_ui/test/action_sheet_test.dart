// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => PixelApp(home: home),
    open: (context, rows) => showPixelActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PixelSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
