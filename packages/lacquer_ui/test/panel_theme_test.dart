// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

LacquerThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? LacquerThemeData.dark()
    : LacquerThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        LacquerApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        LacquerTheme(data: _theme(brightness), child: child),
    card: (child) => LacquerCard(child: child),
    panels: {
      'a dialog': (context, words) => showLacquerDialog<void>(
        context: context,
        builder: (context) => LacquerDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showLacquerBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showLacquerSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showLacquerActionSheet<String>(
        context: context,
        actions: [LacquerSheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showLacquerCommandPalette(
        context,
        commands: [
          LacquerCommand(label: const Text('Rename'), onPressed: () {}),
          LacquerCommand(label: Text(words), onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showLacquerImageViewer(
        context,
        images: [
          RawViewerImage.builder(
            (context) => const SizedBox.expand(),
            size: const Size(100, 80),
            title: words,
          ),
        ],
      ),
    },
    controls: {
      'a menu': (words) => LacquerMenu(
        items: [LacquerMenuItem(label: Text(words), onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
