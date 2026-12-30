// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// held the page for about a second while its programs were compiled, and as the pages
// have none it was the first menu that did.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Ledger', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'popover': (context) => LedgerPopover(
    semanticLabel: 'How',
    title: const Text('Safe to spend'),
    anchor: (context, a) =>
        LedgerButton.text(const Text('How?'), onPressed: a.toggle),
    child: const Text('Less what is due.'),
  ),
  'select': (context) => LedgerSelect<String>(
    labelText: 'Currency',
    value: 'USD',
    items: const [
      LedgerSelectItem(value: 'USD', label: 'US dollar'),
      LedgerSelectItem(value: 'EUR', label: 'Euro'),
    ],
    onChanged: (_) {},
  ),
  'combobox': (context) => LedgerCombobox<String>(
    labelText: 'Payee',
    options: const ['Blue Fern', 'Corner Market'],
    onSelected: (_) {},
  ),
  'dialog': (context) => LedgerButton(
    const Text('Delete'),
    onPressed: () => LedgerDialog.show(
      context,
      title: 'Delete this entry?',
      confirmLabel: 'Delete',
    ),
  ),
  'sheet': (context) => LedgerButton(
    const Text('Send'),
    onPressed: () => LedgerActionSheet.show<String>(
      context,
      title: 'Statement',
      actions: const [LedgerSheetAction('Download', value: 'download')],
    ),
  ),
  'side sheet': (context) => LedgerButton(
    const Text('Filters'),
    onPressed: () => LedgerSideSheet.show<void>(
      context,
      title: 'Filters',
      builder: (context) => const Text('Money in'),
    ),
  ),
  'toast': (context) => LedgerButton(
    const Text('Save'),
    onPressed: () => LedgerToast.show(context, 'Saved'),
  ),
};

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(1206, 2532)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        const key = Key('part');
        await tester.pumpWidget(
          LedgerApp(
            brightness: brightness,
            currency: 'USD',
            home: Center(
              child: ConstrainedBox(
                key: key,
                constraints: const BoxConstraints(maxWidth: 240),
                child: Builder(builder: part),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        final before = tester.allElements.length;
        await tester.tap(find.byKey(key));
        await tester.pump();
        // On its way in, too.
        await tester.pump(const Duration(milliseconds: 60));
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.allElements.length, greaterThan(before));
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        // A toast goes by itself.
        await tester.pump(const Duration(seconds: 30));
        await tester.pumpAndSettle();
      });
    }
  }
}
