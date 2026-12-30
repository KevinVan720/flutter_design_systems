// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// holds the page while its programs are compiled, on the page itself or when the first
// menu opens.
library;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Ant Design', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => AntDropdown(
    items: [AntDropdownItem(label: 'Rename', onPressed: () {})],
    builder: (context, anchor) =>
        AntButton(onPressed: anchor.toggle, child: const Text('More')),
  ),
  'select': (context) => AntSelect<String>(
    semanticLabel: 'Role',
    options: const [
      AntSelectOption(value: 'a', label: 'Editor'),
      AntSelectOption(value: 'b', label: 'Reader'),
    ],
    value: 'a',
    onChanged: (_) {},
  ),
  'popover': (context) => AntPopover(
    title: const Text('Filter'),
    builder: (context, anchor) =>
        AntButton(onPressed: anchor.toggle, child: const Text('Filter')),
    content: (context, close) => const Text('Only open tasks'),
  ),
  'dialog': (context) => AntButton(
    onPressed: () =>
        showAntConfirm(context: context, title: const Text('Delete it?')),
    child: const Text('Delete'),
  ),
  'sheet': (context) => AntButton(
    onPressed: () => showAntActionSheet(
      context: context,
      actions: [AntAction('Duplicate', onPressed: () {})],
    ),
    child: const Text('Send'),
  ),
  'drawer': (context) => AntButton(
    onPressed: () => showAntDrawer<void>(
      context: context,
      title: const Text('Film'),
      builder: (context) => const Text('Its name'),
    ),
    child: const Text('Open'),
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
          AntApp(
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
