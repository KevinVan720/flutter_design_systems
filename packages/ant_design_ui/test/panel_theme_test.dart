// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

AntThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark ? AntThemeData.dark() : AntThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => AntApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        AntTheme(data: _theme(brightness), child: child),
    card: (child) => AntCard(child: child),
    panels: {
      'a dialog': (context, words) => showAntModal<void>(
        context: context,
        builder: (context) =>
            AntModal(title: Text(words), child: const SizedBox(height: 40)),
      ),
      'a sheet': (context, words) => showAntPopup<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showAntDrawer<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showAntActionSheet(
        context: context,
        actions: [AntAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showAntCommandPalette(
        context: context,
        commands: [
          AntCommand(label: 'Rename', onPressed: () {}),
          AntCommand(label: words, onPressed: () {}),
        ],
      ),
    },
  );
}
