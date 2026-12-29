// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

MinimalThemeData _theme(Brightness brightness) =>
    MinimalThemeData.standard(brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) => MinimalApp(brightness: brightness, home: home),
    theme: (brightness, child) =>
        MinimalTheme(data: _theme(brightness), child: child),
    card: (child) => MinimalCard(child: child),
    panels: {
      'a dialog': (context, words) => showMinimalDialog<void>(
        context,
        builder: (context) => MinimalDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showMinimalBottomSheet<void>(
        context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) =>
          showMinimalSheet<void>(context, builder: (context) => Text(words)),
      'an action sheet': (context, words) => showMinimalActionSheet(
        context,
        actions: [MinimalActionSheetAction(Text(words), onPressed: () {})],
      ),
      'a menu': (context, words) => showMinimalMenu(
        context,
        anchor: const Rect.fromLTWH(40, 100, 100, 40),
        items: [MinimalMenuItem(words, onPressed: () {})],
      ),
      'a picture viewer': (context, words) => showMinimalImageViewer(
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
