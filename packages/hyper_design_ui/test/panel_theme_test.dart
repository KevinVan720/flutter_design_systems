// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

HyperThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? HyperThemeData.dark()
    : HyperThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => HyperApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        HyperTheme(data: _theme(brightness), child: child),
    card: (child) => HyperCard(child: child),
    panels: {
      'a dialog': (context, words) => showHyperDialog<void>(
        context: context,
        builder: (context) => HyperDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showHyperBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showHyperSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showHyperActionSheet(
        context: context,
        actions: [HyperSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showHyperCommandPalette(
        context,
        commands: [
          HyperCommand(label: 'Rename', onPressed: () {}),
          HyperCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showHyperImageViewer(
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
      'a menu': (words) => HyperMenu(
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
