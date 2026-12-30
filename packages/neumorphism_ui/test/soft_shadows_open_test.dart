// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// holds the page while its programs are compiled, on the page itself or when the first
// menu opens.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Neumorphism', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => NeumorphicButton(
    onPressed: () => showNeumorphicMenu<String>(
      context,
      anchor: const Rect.fromLTWH(80, 400, 240, 48),
      items: const [NeumorphicMenuItem('rename', label: Text('Rename'))],
    ),
    child: const Text('More'),
  ),
  'select': (context) => NeumorphicSelect<String>(
    labelText: 'Space',
    options: const [NeumorphicMenuItem('quiet', label: Text('Quiet room'))],
    value: 'quiet',
    onChanged: (_) {},
  ),
  'combobox': (context) => NeumorphicCombobox<String>(
    labelText: 'Town',
    options: const ['Hove', 'Lewes'],
    onSelected: (_) {},
  ),
  'popover': (context) => NeumorphicPopover(
    semanticLabel: 'Hours',
    trigger: (context, toggle) =>
        NeumorphicButton(onPressed: toggle, child: const Text('Hours')),
    content: const Text('Nine to six'),
  ),
  'dialog': (context) => NeumorphicButton(
    onPressed: () => showNeumorphicDialog<bool>(
      context,
      builder: (context) =>
          const NeumorphicDialog(title: Text('Keep this?'), actions: []),
    ),
    child: const Text('Keep'),
  ),
  'sheet': (context) => NeumorphicButton(
    onPressed: () => showNeumorphicSheet<void>(
      context,
      builder: (context, close) => NeumorphicSheet(
        title: const Text('Filters'),
        onClose: close,
        child: const Text('Every room'),
      ),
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
          NeumorphicApp(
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
      const NeumorphicApp(
        home: Center(
          child: NeumorphicSurface(
            cast: NeumorphicSurfaceLevel.part,
            style: NeumorphicStyle(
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
