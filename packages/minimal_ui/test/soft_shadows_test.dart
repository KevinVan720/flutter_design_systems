// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// held the page for about a second while its programs were compiled, and as the pages
// have none it was the first menu that did.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Minimal', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => MinimalMenu(
    semanticLabel: 'More',
    items: [MinimalMenuItem('Rename', onPressed: () {})],
    child: const Text('More'),
  ),
  'select': (context) => MinimalSelect(
    labelText: 'Repeats',
    value: 'day',
    options: const [
      MinimalSelectOption('day', 'Every day'),
      MinimalSelectOption('week', 'Every week'),
    ],
    onChanged: (_) {},
  ),
  'combobox': (context) => MinimalCombobox<String>(
    labelText: 'City',
    options: const ['Lisbon', 'London', 'Lyon'],
    onSelected: (_) {},
  ),
  'popover': (context) => MinimalPopover(
    anchor: (context, toggle, open) =>
        MinimalButton(onPressed: toggle, child: const Text('Filters')),
    content: (context, close) => const Text('None yet'),
  ),
  'dialog': (context) => MinimalButton(
    onPressed: () => showMinimalDialog<bool>(
      context,
      builder: (context) => const MinimalDialog(
        title: Text('Archive?'),
        confirmLabel: Text('Archive'),
        cancelLabel: Text('Keep'),
      ),
    ),
    child: const Text('Archive'),
  ),
  'sheet': (context) => MinimalButton(
    onPressed: () => showMinimalBottomSheet<void>(
      context,
      title: const Text('New habit'),
      builder: (context) => const Text('Its name'),
    ),
    child: const Text('New'),
  ),
  'snack bar': (context) => MinimalButton(
    onPressed: () => showMinimalSnackBar(
      context,
      'Archived',
      actionLabel: 'Undo',
      onAction: () {},
    ),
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
          MinimalApp(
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
