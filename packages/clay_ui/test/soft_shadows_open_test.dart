// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// holds the page while its programs are compiled, on the page itself or when the first
// menu opens.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Claymorphism', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => ClayMenu(
    items: [ClayMenuItem(label: const Text('Edit'), onPressed: () {})],
    builder: (context, toggle, open) =>
        ClayButton(onPressed: toggle, child: const Text('More')),
  ),
  'select': (context) => ClaySelect<String>(
    labelText: 'Repeat',
    value: 'daily',
    items: const [
      ClaySelectItem(value: 'daily', label: Text('Every day')),
      ClaySelectItem(value: 'weekdays', label: Text('Weekdays')),
    ],
    onChanged: (_) {},
  ),
  'combobox': (context) => ClayCombobox<String>(
    labelText: 'Category',
    options: const ['Health', 'Mind', 'Home'],
    onSelected: (_) {},
  ),
  'popover': (context) => ClayPopover(
    builder: (context, toggle, open) =>
        ClayButton(onPressed: toggle, child: const Text('Streak')),
    content: (context, close) => const Text('Twelve days running'),
  ),
  'dialog': (context) => ClayButton(
    onPressed: () => showClayDialog<bool>(
      context: context,
      builder: (context) => const ClayDialog(title: Text('Delete it?')),
    ),
    child: const Text('Delete'),
  ),
  'sheet': (context) => ClayButton(
    onPressed: () => showClayActionSheet<String>(
      context: context,
      title: 'Drink water',
      actions: const [ClaySheetAction(label: Text('Pause'), value: 'pause')],
    ),
    child: const Text('Send'),
  ),
  'side sheet': (context) => ClayButton(
    onPressed: () => showClaySideSheet<void>(
      context: context,
      title: 'Filters',
      builder: (context) => const Text('Every habit'),
    ),
    child: const Text('Filters'),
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
          ClayApp(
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

  testWidgets('the shadow that a style gives', (tester) async {
    await tester.pumpWidget(
      const ClayApp(
        home: Center(
          child: ClayCard(
            style: ClayStyle(
              shadows: WidgetStatePropertyAll([
                BoxShadow(blurRadius: 12, offset: Offset(0, 4)),
              ]),
            ),
            child: Text('Doors'),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
  });
}
