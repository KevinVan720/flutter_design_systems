// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

ApplianceThemeData _theme(Brightness brightness) =>
    brightness == Brightness.dark
    ? ApplianceThemeData.dark()
    : ApplianceThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        ApplianceApp(theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        ApplianceTheme(data: _theme(brightness), child: child),
    card: (child) => AppliancePanel(child: child),
    panels: {
      'a dialog': (context, words) => showApplianceDialog<void>(
        context: context,
        builder: (context) => ApplianceDialog(title: Text(words)),
      ),
      'a sheet': (context, words) => showApplianceBottomSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'a side sheet': (context, words) => showApplianceSideSheet<void>(
        context: context,
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => showApplianceActionSheet(
        context: context,
        actions: [ApplianceSheetAction(Text(words), onPressed: () {})],
      ),
      'a command palette': (context, words) => showApplianceCommandPalette(
        context: context,
        commands: [
          RawCommand(label: 'Rename', onPressed: () {}),
          RawCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showApplianceImageViewer(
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
      'a menu': (words) => ApplianceMenu(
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
