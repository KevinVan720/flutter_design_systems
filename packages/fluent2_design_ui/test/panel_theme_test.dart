// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

Fluent2ThemeData _theme(Brightness brightness) =>
    Fluent2ThemeData.lapis(brightness);

void main() {
  testPanelTheme(
    app: (brightness, home) => Fluent2App(brightness: brightness, home: home),
    theme: (brightness, child) =>
        Fluent2Theme(data: _theme(brightness), child: child),
    card: (child) =>
        Fluent2Card(children: [SizedBox(height: 200, child: child)]),
    panels: {
      'a dialog': (context, words) => showFluent2Dialog<void>(
        context,
        builder: (context) => Fluent2Dialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showFluent2BottomSheet<void>(
        context,
        builder: (context) => Fluent2BottomSheet(child: Text(words)),
      ),
      'a side sheet': (context, words) => showFluent2Sheet<void>(
        context,
        builder: (context, close) =>
            Fluent2Sheet(title: const Text('Filters'), child: Text(words)),
      ),
      'an action sheet': (context, words) => showFluent2ActionSheet<String>(
        context,
        actions: [Fluent2ActionSheetAction(words, words)],
      ),
      'a menu': (context, words) => showFluent2Menu<String>(
        context,
        items: [Fluent2MenuItem(words, words)],
      ),
      'a picture viewer': (context, words) => showFluent2ImageViewer(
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
