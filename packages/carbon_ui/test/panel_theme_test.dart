// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

CarbonThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? CarbonThemeData.dark()
    : CarbonThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => CarbonApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        CarbonTheme(data: _theme(brightness), child: child),
    card: (child) => CarbonCard(child: child),
    panels: {
      'a dialog': (context, words) => showCarbonDialog<void>(
        context: context,
        builder: (context) => CarbonDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showCarbonBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showCarbonSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showCarbonActionSheet<String>(
        context: context,
        actions: [CarbonSheetAction(label: words, value: words)],
      ),
      'a command palette': (context, words) => showCarbonCommandPalette(
        context,
        commands: [
          CarbonCommand(label: 'Rename', onPressed: () {}),
          CarbonCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showCarbonImageViewer(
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
      'a menu': (words) => CarbonMenu(
        items: [CarbonMenuItem(label: words, onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
