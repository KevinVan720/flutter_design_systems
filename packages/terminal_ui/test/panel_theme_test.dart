// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

TermThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? TermThemeData.dark()
    : TermThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => TermApp(brightness: brightness, home: home),
    theme: (brightness, child) =>
        TermTheme(data: _theme(brightness), child: child),
    panels: {
      'a dialog': (context, words) => showTermDialog<void>(
        context: context,
        builder: (context) => TermDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showTermSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showTermSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showTermActionSheet<String>(
        context: context,
        actions: [TermSheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showTermCommandPalette(
        context: context,
        commands: [RawCommand(label: words, onPressed: () {})],
      ),
      'a picture viewer': (context, words) => showTermImageViewer(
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
  );
}
