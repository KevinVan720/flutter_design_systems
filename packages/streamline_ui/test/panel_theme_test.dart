// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

StreamlineThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark()
    : StreamlineThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        StreamlineApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        StreamlineTheme(data: _theme(brightness), child: child),
    card: (child) => StreamlineCard(child: child),
    panels: {
      'a dialog': (context, words) => showStreamlineDialog<void>(
        context: context,
        builder: (context) => StreamlineDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showStreamlineBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showStreamlineSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showStreamlineActionSheet(
        context: context,
        actions: [StreamlineSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showStreamlineCommandPalette(
        context,
        commands: [
          StreamlineCommand(label: 'Rename', onPressed: () {}),
          StreamlineCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showStreamlineImageViewer(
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
      'a menu': (words) => StreamlineMenu(
        entries: [StreamlineMenuEntry(label: words, onPressed: () {})],
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
