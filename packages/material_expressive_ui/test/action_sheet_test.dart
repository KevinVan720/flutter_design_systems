// A bottom sheet that lists more actions than fit, as Material has them in place of an action sheet, keeps clear of a
// phone's bars and scrolls.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => ExpressiveApp(home: home),
    open: (context, rows) => showExpressiveBottomSheet<void>(
      context,
      builder: (context) => SingleChildScrollView(
        child: Column(
          children: [
            for (final row in rows)
              ExpressiveListTile(
                title: Text(row),
                onTap: () => Navigator.pop(context),
              ),
          ],
        ),
      ),
    ),
    cancel: null,
  );
}
