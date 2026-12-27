// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => RetroDesktopApp(home: home),
    open: (context, rows) => showRetroDesktopActionSheet(
      context,
      title: 'Move to',
      actions: [
        for (final row in rows)
          RetroDesktopActionSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
