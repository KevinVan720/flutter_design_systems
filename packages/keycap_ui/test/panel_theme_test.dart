// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

KeycapThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? KeycapThemeData.dark()
    : KeycapThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => KeycapApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        KeycapTheme(data: _theme(brightness), child: child),
    card: (child) => KeycapCard(child: child),
    panels: {
      'a dialog': (context, words) => showKeycapDialog<void>(
        context: context,
        builder: (context) => KeycapDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showKeycapBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showKeycapSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showKeycapActionSheet(
        context: context,
        actions: [KeycapSheetAction(Text(words), onPressed: () {})],
      ),
      'a command palette': (context, words) => showKeycapCommandPalette(
        context: context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showKeycapImageViewer(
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
      'a menu': (words) => KeycapMenu(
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
