// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// holds the page while its programs are compiled, on the page itself or when the first
// menu opens.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Material 3 Expressive', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => ExpressiveFilledButton(
    onPressed: () => showExpressiveMenu(
      context,
      entries: [ExpressiveMenuItem(const Text('Rename'), onPressed: () {})],
    ),
    child: const Text('More'),
  ),
  'select': (context) => ExpressiveSelect<String>(
    labelText: 'Tag',
    options: const [
      ExpressiveSelectOption('red', 'Red'),
      ExpressiveSelectOption('blue', 'Blue'),
    ],
    value: 'red',
    onChanged: (_) {},
  ),
  'popover': (context) => ExpressiveFilledButton(
    onPressed: () => showExpressivePopover(
      context,
      builder: (context) => const Text('Saved to your library'),
    ),
    child: const Text('Saved'),
  ),
  'dialog': (context) => ExpressiveFilledButton(
    onPressed: () => showExpressiveDialog<bool>(
      context: context,
      builder: (context) => const ExpressiveDialog(title: Text('Delete it?')),
    ),
    child: const Text('Delete'),
  ),
  'sheet': (context) => ExpressiveFilledButton(
    onPressed: () => ExpressiveSheet.show<void>(
      context,
      title: 'Filters',
      builder: (context) => const Text('Every one'),
    ),
    child: const Text('Filters'),
  ),
  'snack bar': (context) => ExpressiveElevatedButton(
    onPressed: () => showExpressiveSnackBar(context, 'Saved'),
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
          ExpressiveApp(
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
        await tester.pump(const Duration(seconds: 1));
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
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
