// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

BrutalThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? BrutalThemeData.dark()
    : BrutalThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => BrutalApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        BrutalTheme(data: _theme(brightness), child: child),
    card: (child) => BrutalListTile(
      title: const Text('Drafts'),
      selected: true,
      trailing: SizedBox(width: 120, height: 48, child: child),
    ),
    panels: {
      'a dialog': (context, words) => showBrutalDialog<void>(
        context: context,
        builder: (context) => BrutalDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showBrutalSheet<void>(
        context: context,
        builder: (context) => BrutalSheet(child: Text(words)),
      ),
      'a side sheet': (context, words) => showBrutalSideSheet<void>(
        context: context,
        title: 'Filters',
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showBrutalActionSheet<String>(
        context: context,
        title: 'Move to',
        actions: [BrutalSheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showBrutalCommandPalette(
        context,
        commands: [
          BrutalCommand(label: 'Rename', onPressed: () {}),
          BrutalCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showBrutalImageViewer(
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
      'a menu': (words) => BrutalMenu(
        items: [BrutalMenuItem(label: Text(words), onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
