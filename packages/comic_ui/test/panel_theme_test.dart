// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

ComicThemeData _theme(Brightness brightness) =>
    ComicThemeData.fromPalette(ComicThemeData.defaultPalette, brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) => ComicApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        ComicTheme(data: _theme(brightness), child: child),
    card: (child) => ComicCard(
      title: const Text('Drafts'),
      children: [SizedBox(height: 200, child: child)],
    ),
    panels: {
      'a dialog': (context, words) => showComicDialog<void>(
        context,
        builder: (context) => ComicDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showComicBottomSheet<void>(
        context,
        builder: (context) => ComicBottomSheet(child: Text(words)),
      ),
      'a side sheet': (context, words) => showComicSheet<void>(
        context,
        builder: (context) => ComicSheet(child: Text(words)),
      ),
      'an action sheet': (context, words) => showComicActionSheet<String>(
        context,
        actions: [ComicSheetAction(words, value: words)],
      ),
      'a command palette': (context, words) => showComicCommand(
        context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a menu': (context, words) => showComicMenu<String>(
        context,
        anchor: const Rect.fromLTWH(40, 100, 100, 40),
        items: [ComicMenuItem(words, words)],
      ),
    },
  );
}
