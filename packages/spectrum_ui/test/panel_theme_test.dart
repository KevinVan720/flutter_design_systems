// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

SpectrumThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? SpectrumThemeData.dark()
    : SpectrumThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        SpectrumApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        SpectrumTheme(data: _theme(brightness), child: child),
    card: (child) => SpectrumCard(child: child),
    panels: {
      'a dialog': (context, words) => showSpectrumDialog<void>(
        context: context,
        builder: (context) => SpectrumDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showSpectrumBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showSpectrumSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showSpectrumActionSheet(
        context: context,
        actions: [SpectrumSheetAction(words, onPressed: () {})],
      ),
      'a command palette': (context, words) => showSpectrumCommandPalette(
        context,
        commands: [
          SpectrumCommand(label: 'Rename', onPressed: () {}),
          SpectrumCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showSpectrumImageViewer(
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
      'a menu': (words) => SpectrumMenu(
        entries: [SpectrumMenuEntry(label: words, onPressed: () {})],
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
