// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

PixelThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark()
    : PixelThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => PixelApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        PixelTheme(data: _theme(brightness), child: child),
    card: (child) => PixelCard(child: child),
    panels: {
      'a dialog': (context, words) => showPixelDialog<void>(
        context: context,
        builder: (context) => PixelDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showPixelBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showPixelSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showPixelActionSheet(
        context: context,
        actions: [PixelSheetAction(Text(words), onPressed: () {})],
      ),
      'a command palette': (context, words) => showPixelCommandPalette(
        context,
        commands: [
          PixelCommand(label: 'Rename', onPressed: () {}),
          PixelCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showPixelImageViewer(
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
      'a menu': (words) => PixelMenu(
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
