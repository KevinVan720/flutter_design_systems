// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// holds the page while its programs are compiled, on the page itself or when the first
// menu opens.
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/plain_web.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Frosted Glass', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => FrostedButton(
    onPressed: () => showFrostedMenu<String>(
      context,
      items: const [FrostedMenuItem('rename', Text('Rename'))],
    ),
    child: const Text('More'),
  ),
  'select': (context) => FrostedSelect<String>(
    labelText: 'Room',
    options: const [
      FrostedSelectOption('k', Text('Kitchen')),
      FrostedSelectOption('s', Text('Study')),
    ],
    value: 'k',
    onChanged: (_) {},
  ),
  'popover': (context) => FrostedPopover(
    semanticLabel: 'Filter',
    builder: (context, controller, _) => FrostedButton.glass(
      onPressed: controller.open,
      child: const Text('Filter'),
    ),
    content: const Text('Only unread'),
  ),
  'dialog': (context) => FrostedButton(
    onPressed: () => showFrostedDialog<bool>(
      context,
      builder: (context) => const FrostedDialog(
        title: Text('Delete it?'),
        confirmLabel: Text('Delete'),
        cancelLabel: Text('Cancel'),
      ),
    ),
    child: const Text('Delete'),
  ),
  'sheet': (context) => FrostedButton(
    onPressed: () => showFrostedActionSheet<String>(
      context,
      builder: (context) => const FrostedActionSheet<String>(
        actions: [FrostedActionSheetAction(Text('Camera'), value: 'camera')],
      ),
    ),
    child: const Text('Send'),
  ),
  'toast': (context) => FrostedButton(
    onPressed: () => FrostedToast.show(context, const Text('Moved')),
    child: const Text('Move'),
  ),
};

void main() {
  // As in a browser, where the glass casts its shadows itself.
  setUp(() => frostedOnWeb = true);
  tearDown(() => frostedOnWeb = kIsWeb);

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(1206, 2532)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        const key = Key('part');
        await tester.pumpWidget(
          FrostedApp(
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

  testWidgets('a done mark, a meter and a heatmap', (tester) async {
    tester.view
      ..physicalSize = const Size(1206, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FrostedApp(
        home: Builder(
          builder: (context) => Column(
            children: [
              const FrostedDoneMark(),
              FrostedMeter(0.92, hue: FrostedTheme.of(context).hues.orchid),
              const FrostedHeatmap(
                semanticLabel: 'Glasses by hour',
                rowLabels: ['Mon', 'Tue'],
                columnLabels: ['8 AM', '12 PM', '4 PM'],
                values: [
                  [1, 3, 2],
                  [0, 4, null],
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
  });

  testWidgets('a picture that has none yet', (tester) async {
    tester.view
      ..physicalSize = const Size(1206, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const FrostedApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 48, height: 36, child: FrostedMedia(seed: 'a')),
              SizedBox(width: 240, height: 90, child: FrostedMedia(seed: 'b')),
              SizedBox(width: 90, height: 240, child: FrostedMedia(seed: 'c')),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
  });
}
