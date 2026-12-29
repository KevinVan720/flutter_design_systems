// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

PolariscopeThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark()
    : PolariscopeThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        PolariscopeApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        PolariscopeTheme(data: _theme(brightness), child: child),
    card: (child) => PolariscopeCard(child: child),
    panels: {
      'a dialog': (context, words) => showPolariscopeDialog<void>(
        context: context,
        builder: (context) => PolariscopeDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showPolariscopeBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showPolariscopeSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showPolariscopeActionSheet(
        context: context,
        actions: [PolariscopeSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showPolariscopeCommandPalette(
        context,
        commands: [
          PolariscopeCommand(label: 'Rename', onPressed: () {}),
          PolariscopeCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showPolariscopeImageViewer(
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
      'a menu': (words) => PolariscopeMenu(
        entries: [PolariscopeMenuEntry(label: words, onPressed: () {})],
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
