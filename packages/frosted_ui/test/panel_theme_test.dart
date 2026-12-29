// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

FrostedThemeData _theme(Brightness brightness) =>
    FrostedThemeData.opal(brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) => FrostedApp(brightness: brightness, home: home),
    theme: (brightness, child) =>
        FrostedTheme(data: _theme(brightness), child: child),
    card: (child) => FrostedCard(child: child),
    panels: {
      'a dialog': (context, words) => showFrostedDialog<void>(
        context,
        builder: (context) => FrostedDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showFrostedBottomSheet<void>(
        context,
        builder: (context) => FrostedBottomSheet(child: Text(words)),
      ),
      'an action sheet': (context, words) => showFrostedActionSheet<String>(
        context,
        builder: (context) => FrostedActionSheet<String>(
          actions: [FrostedActionSheetAction(Text(words), value: words)],
        ),
      ),
      'a menu': (context, words) => showFrostedMenu<String>(
        context,
        items: [FrostedMenuItem(words, Text(words))],
      ),
    },
  );
}
