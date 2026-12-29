// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

AuroraThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? AuroraThemeData.dark()
    : AuroraThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => AuroraApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        AuroraTheme(data: _theme(brightness), child: child),
    card: (child) => AuroraCard(child: child),
    panels: {
      'a dialog': (context, words) => showAuroraDialog<void>(
        context: context,
        builder: (context) => AuroraDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showAuroraBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showAuroraSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showAuroraActionSheet(
        context: context,
        actions: [AuroraSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showAuroraCommandPalette(
        context,
        commands: [
          AuroraCommand(label: 'Rename', onPressed: () {}),
          AuroraCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showAuroraImageViewer(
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
      'a menu': (words) => AuroraMenu(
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
