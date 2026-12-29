// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

ClayThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? ClayThemeData.dark()
    : ClayThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => ClayApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        ClayTheme(data: _theme(brightness), child: child),
    card: (child) => ClayCard(child: child),
    panels: {
      'a dialog': (context, words) => showClayDialog<void>(
        context: context,
        builder: (context) => ClayDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showClayBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showClaySideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showClayActionSheet<String>(
        context: context,
        actions: [ClaySheetAction(label: Text(words), value: words)],
      ),
      'a command palette': (context, words) => showClayCommandPalette(
        context,
        commands: [
          ClayCommand(label: 'Rename', onPressed: () {}),
          ClayCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showClayImageViewer(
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
      'a menu': (words) => ClayMenu(
        items: [ClayMenuItem(label: Text(words), onPressed: () {})],
        builder: (context, toggle, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
