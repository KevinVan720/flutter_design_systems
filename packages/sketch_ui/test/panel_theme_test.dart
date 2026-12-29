// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

SketchThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? SketchThemeData.dark()
    : SketchThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => SketchApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        SketchTheme(data: _theme(brightness), child: child),
    card: (child) => SketchCard(child: child),
    panels: {
      'a dialog': (context, words) => showSketchDialog<void>(
        context: context,
        builder: (context) => SketchDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showSketchBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showSketchSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showSketchActionSheet<String>(
        context: context,
        actions: [SketchSheetAction(label: words, value: words)],
      ),
      'a command palette': (context, words) => showSketchCommandPalette(
        context,
        commands: [
          SketchCommand(label: 'Rename', onPressed: () {}),
          SketchCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showSketchImageViewer(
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
      'a menu': (words) => SketchMenu(
        items: [SketchMenuItem(label: words, onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
