// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// held the page for about a second while its programs were compiled, and as the pages
// have none it was the first menu that did.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Civic', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => CivicMenu<String>(
    semanticLabel: 'Actions',
    items: const [CivicMenuItem(value: 'print', label: 'Print')],
    onSelected: (_) {},
    builder: (context, anchor) =>
        CivicButton(onPressed: anchor.toggle, child: const Text('Actions')),
  ),
  'select': (context) => CivicSelect<String>(
    labelText: 'Zone',
    value: 'a',
    items: const [
      CivicSelectItem(value: 'a', label: 'Old Town'),
      CivicSelectItem(value: 'b', label: 'Harbourside'),
    ],
    onChanged: (_) {},
  ),
  'combobox': (context) => CivicCombobox<String>(
    labelText: 'Street',
    options: const ['High Street', 'Quay Street'],
    onSelected: (_) {},
  ),
  'popover': (context) => CivicPopover(
    title: const Text('Visitors'),
    content: const Text('Less than 14 days.'),
    builder: (context, anchor) =>
        CivicButton(onPressed: anchor.toggle, child: const Text('Who?')),
  ),
  'dialog': (context) => CivicButton(
    onPressed: () => showCivicDialog<bool>(
      context: context,
      builder: (context) =>
          const CivicDialog(title: Text('Cancel it?'), actions: []),
    ),
    child: const Text('Cancel'),
  ),
  'sheet': (context) => CivicButton(
    onPressed: () => showCivicActionSheet<String>(
      context: context,
      title: const Text('Application'),
      actions: const [CivicActionSheetAction(value: 'print', label: 'Print')],
    ),
    child: const Text('Send'),
  ),
  'side sheet': (context) => CivicButton(
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: const Text('Filter'),
      builder: (context) => const Text('Status'),
    ),
    child: const Text('Filter'),
  ),
  'toast': (context) => CivicButton(
    onPressed: () => CivicToast.show(context, 'Saved'),
    child: const Text('Save'),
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
          CivicApp(
            brightness: brightness,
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
