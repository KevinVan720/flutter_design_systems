// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

OneThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark ? OneThemeData.dark() : OneThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => OneApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        OneTheme(data: _theme(brightness), child: child),
    card: (child) => OneCard(child: child),
    panels: {
      'a dialog': (context, words) => showOneDialog<void>(
        context: context,
        builder: (context) => OneDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showOneBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showOneSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showOneActionSheet(
        context: context,
        actions: [OneSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showOneCommandPalette(
        context,
        commands: [
          OneCommand(label: 'Rename', onPressed: () {}),
          OneCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showOneImageViewer(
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
      'a menu': (words) => OneMenu(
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
