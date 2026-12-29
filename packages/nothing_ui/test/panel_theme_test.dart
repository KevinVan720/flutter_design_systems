// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

NothingThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? NothingThemeData.dark()
    : NothingThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        NothingApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        NothingTheme(data: _theme(brightness), child: child),
    card: (child) => NothingCard(child: child),
    panels: {
      'a dialog': (context, words) => showNothingDialog<void>(
        context: context,
        builder: (context) => NothingDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showNothingBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showNothingSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showNothingActionSheet(
        context: context,
        actions: [NothingSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showNothingCommandPalette(
        context,
        commands: [
          NothingCommand(label: 'Rename', onPressed: () {}),
          NothingCommand(label: words, onPressed: () {}),
        ],
      ),
    },
    controls: {
      'a menu': (words) => NothingMenu(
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
