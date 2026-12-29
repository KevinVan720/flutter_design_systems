// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

StudioThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? StudioThemeData.dark()
    : StudioThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => StudioApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        StudioTheme(data: _theme(brightness), child: child),
    card: (child) => StudioPanel(child: child),
    panels: {
      'a dialog': (context, words) => showStudioDialog<void>(
        context: context,
        builder: (context) => StudioDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showStudioBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showStudioSideSheet<void>(
        context: context,
        title: 'Filters',
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showStudioActionSheet<String>(
        context: context,
        title: 'Move to',
        actions: [StudioSheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showStudioCommandPalette(
        context,
        commands: [
          StudioCommand(label: 'Rename', onPressed: () {}),
          StudioCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showStudioImageViewer(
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
      'a menu': (words) => StudioMenu(
        items: [StudioMenuItem(label: Text(words), onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
