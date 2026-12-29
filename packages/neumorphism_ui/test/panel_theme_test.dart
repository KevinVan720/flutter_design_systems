// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

NeumorphicThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark
    ? NeumorphicThemeData.dark()
    : NeumorphicThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        NeumorphicApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        NeumorphicTheme(data: _theme(brightness), child: child),
    card: (child) =>
        NeumorphicCard(children: [SizedBox(height: 200, child: child)]),
    panels: {
      'a dialog': (context, words) => showNeumorphicDialog<void>(
        context,
        builder: (context) => NeumorphicDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showNeumorphicBottomSheet<void>(
        context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showNeumorphicSheet<void>(
        context,
        builder: (context, close) => Text(words),
      ),
      'an action sheet': (context, words) => showNeumorphicActionSheet<String>(
        context,
        actions: [NeumorphicActionSheetAction(words, label: Text(words))],
      ),
      'a command palette': (context, words) => showNeumorphicCommand(
        context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a menu': (context, words) => showNeumorphicMenu<String>(
        context,
        anchor: const Rect.fromLTWH(40, 100, 100, 40),
        items: [NeumorphicMenuItem(words, label: Text(words))],
      ),
      'a picture viewer': (context, words) => showNeumorphicImageViewer(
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
  );
}
