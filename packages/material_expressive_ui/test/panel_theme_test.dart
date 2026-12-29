// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

ExpressiveThemeData _theme(Brightness brightness) =>
    ExpressiveThemeData.baseline(brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        ExpressiveApp(brightness: brightness, home: home),
    theme: (brightness, child) =>
        ExpressiveTheme(data: _theme(brightness), child: child),
    card: (child) => ExpressiveCard(child: child),
    panels: {
      'a dialog': (context, words) => showExpressiveDialog<void>(
        context: context,
        builder: (context) => ExpressiveDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showExpressiveBottomSheet<void>(
        context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => ExpressiveSheet.show<void>(
        context,
        builder: (context) => Text(words),
      ),
      'a menu': (context, words) => showExpressiveMenu(
        context,
        entries: [ExpressiveMenuItem(Text(words), onPressed: () {})],
      ),
      'a picture viewer': (context, words) => showExpressiveImageViewer(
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
