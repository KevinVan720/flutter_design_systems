// An open dialog, sheet or menu follows the app's theme when it changes, and keeps
// a theme that stands round what opened it.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

LedgerThemeData _theme(Brightness brightness) => brightness == Brightness.dark
    ? LedgerThemeData.dark()
    : LedgerThemeData.light();

void main() {
  testPanelTheme(
    app: (brightness, home) =>
        LedgerApp(currency: 'USD', theme: _theme(brightness), home: home),
    theme: (brightness, child) =>
        LedgerTheme(data: _theme(brightness), child: child),
    panels: {
      'a dialog': (context, words) => LedgerDialog.show(context, title: words),
      'a sheet': (context, words) => LedgerSheet.show<void>(
        context,
        title: 'Filters',
        builder: (context) => [Text(words)],
      ),
      'a side sheet': (context, words) => LedgerSideSheet.show<void>(
        context,
        title: 'Filters',
        builder: (context) => Text(words),
      ),
      'an action sheet': (context, words) => LedgerActionSheet.show<String>(
        context,
        title: 'Move to',
        actions: [LedgerSheetAction(words, value: words)],
      ),
      'a command palette': (context, words) => LedgerCommandPalette.show(
        context,
        commands: [
          LedgerCommand(label: 'Rename', onPressed: () {}),
          LedgerCommand(label: words, onPressed: () {}),
        ],
      ),
      'a picture viewer': (context, words) => showLedgerImageViewer(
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
