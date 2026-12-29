// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

HologramThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? HologramThemeData.dark()
    : HologramThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        HologramApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        HologramTheme(data: _theme(brightness), child: child),
    card: (child) => HologramCard(child: child),
    panels: {
      'a dialog': (context, words) => showHologramDialog<void>(
        context: context,
        builder: (context) => HologramDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showHologramBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showHologramSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showHologramActionSheet(
        context: context,
        actions: [HologramSheetAction(Text(words), onPressed: () {})],
      ),
      'a command palette': (context, words) => showHologramCommandPalette(
        context,
        commands: [
          HologramCommand(label: 'Rename', onPressed: () {}),
          HologramCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showHologramImageViewer(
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
      'a menu': (words) => HologramMenu(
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
