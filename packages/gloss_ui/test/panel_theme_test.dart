// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

GlossThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? GlossThemeData.dark()
    : GlossThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => GlossApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        GlossTheme(data: _theme(brightness), child: child),
    card: (child) => GlossCard(child: child),
    panels: {
      'a dialog': (context, words) => showGlossDialog<void>(
        context: context,
        builder: (context) => GlossDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showGlossSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showGlossSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showGlossActionSheet<String>(
        context: context,
        actions: [GlossSheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showGlossCommandPalette(
        context,
        commands: [
          GlossCommand(label: const Text('Rename'), onPressed: () {}),
          GlossCommand(label: Text(words), onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showGlossImageViewer(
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
      'a menu': (words) => GlossMenu(
        items: [GlossMenuItem(label: Text(words), onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
