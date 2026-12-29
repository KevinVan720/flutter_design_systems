// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

RetroDesktopThemeData _theme(Brightness brightness) =>
    RetroDesktopThemeData.classic(brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        RetroDesktopApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        RetroDesktopTheme(data: _theme(brightness), child: child),
    card: (child) => RetroDesktopCard(child: child),
    panels: {
      'a dialog': (context, words) => showRetroDesktopDialog<void>(
        context,
        builder: (context) => RetroDesktopDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showRetroDesktopBottomSheet<void>(
        context,
        builder: (context) => RetroDesktopBottomSheet(child: Text(words)),
      ),
      'a side sheet': (context, words) => showRetroDesktopSheet<void>(
        context,
        title: 'Filters',
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showRetroDesktopActionSheet(
        context,
        actions: [RetroDesktopActionSheetAction(words, onPressed: () {})],
      ),
      'a menu': (context, words) => showRetroDesktopMenu<String>(
        context,
        anchor: const Rect.fromLTWH(40, 100, 100, 40),
        items: [RetroDesktopMenuItem(words, words)],
      ),
      'a picture viewer': (context, words) => showRetroDesktopImageViewer(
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
