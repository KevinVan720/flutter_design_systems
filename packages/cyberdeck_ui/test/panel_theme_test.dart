// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

CyberdeckThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark
    ? CyberdeckThemeData.dark()
    : CyberdeckThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        CyberdeckApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        CyberdeckTheme(data: _theme(brightness), child: child),
    card: (child) => CyberdeckCard(child: child),
    panels: {
      'a dialog': (context, words) => showCyberdeckDialog<void>(
        context: context,
        builder: (context) => CyberdeckDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showCyberdeckBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showCyberdeckSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showCyberdeckActionSheet(
        context: context,
        actions: [
          CyberdeckActionSheetItem(label: Text(words), onPressed: () {}),
        ],
      ),
      'a command palette': (context, words) => showCyberdeckCommandPalette(
        context: context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showCyberdeckImageViewer(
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
      'a menu': (words) => CyberdeckMenu(
        items: [CyberdeckMenuItem(label: Text(words), onPressed: () {})],
        anchorBuilder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
