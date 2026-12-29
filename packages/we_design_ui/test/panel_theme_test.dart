// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';
import 'package:we_design_ui/we_design_ui.dart';

WeThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark ? WeThemeData.dark() : WeThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => WeApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        WeTheme(data: _theme(brightness), child: child),
    card: (child) => WeCard(child: child),
    panels: {
      'a dialog': (context, words) => showWeDialog<void>(
        context: context,
        builder: (context) => WeDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showWeBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showWeSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showWeActionSheet(
        context: context,
        actions: [WeSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showWeCommandPalette(
        context,
        commands: [
          WeCommand(label: 'Rename', onPressed: () {}),
          WeCommand(label: words, onPressed: () {}),
        ],
      ),
    },
    controls: {
      'a menu': (words) => WeMenu(
        entries: [RawMenuEntry(label: words, onPressed: () {})],
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
