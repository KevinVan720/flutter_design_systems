// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

CivicThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? CivicThemeData.dark()
    : CivicThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) => CivicApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        CivicTheme(data: _theme(brightness), child: child),
    card: (child) => CivicCard(child: child),
    panels: {
      'a dialog': (context, words) => showCivicDialog<void>(
        context: context,
        builder: (context) => CivicDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showCivicBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showCivicSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showCivicActionSheet<String>(
        context: context,
        actions: [CivicActionSheetAction(label: words, value: words)],
      ),
      'a command palette': (context, words) => showCivicCommandPalette(
        context: context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showCivicImageViewer(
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
      'a menu': (words) => CivicMenu<String>(
        items: [CivicMenuItem(value: words, label: words)],
        onSelected: (_) {},
        builder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
      ),
    },
  );
}
