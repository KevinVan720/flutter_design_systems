// No part draws a glow or a shade that the web's engine blurs in passes of its own.
// It did so for the focus's glow and for a glazed part's light, again in every frame.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import '../example/lib/presets/clay_presets.dart';

const _check = DesignBlurCheck(label: 'Clay', mostOnWeb: 0);

void main() {
  for (final (preset, brightness) in [
    for (final preset in clayPresets)
      for (final brightness in Brightness.values) (preset, brightness),
  ]) {
    testWidgets('the everyday parts, ${preset.name}, ${brightness.name}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1206, 3600)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      // Each part shows the keys' focus, too.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        ClayApp(
          theme: preset.theme(Brightness.light),
          darkTheme: preset.theme(Brightness.dark),
          brightness: brightness,
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                ClayTextField(focusNode: field, labelText: 'Name'),
                ClayButton(onPressed: () {}, child: const Text('Save')),
                ClayButton(
                  onPressed: () {},
                  autofocus: true,
                  child: const Text('Send'),
                ),
                const ClayButton(onPressed: null, child: Text('Later')),
                for (final on in [true, false]) ...[
                  ClaySwitch(
                    value: on,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                  ClayCheckbox(
                    value: on,
                    semanticLabel: 'Done',
                    onChanged: (_) {},
                  ),
                  ClayChip(
                    label: const Text('Mine'),
                    selected: on,
                    onSelected: (_) {},
                  ),
                ],
                ClaySlider(
                  value: 0.4,
                  semanticLabel: 'Volume',
                  onChanged: (_) {},
                ),
                const ClayProgressBar(value: 0.6, semanticLabel: 'Copied'),
                const ClayCard(child: Text('Today')),
                const ClayBadge(count: 3),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);

      field.requestFocus();
      await tester.pumpAndSettle();
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);

      final held = await tester.startGesture(
        tester.getCenter(find.text('Save')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      await held.up();
      await tester.pumpAndSettle();
    });
  }
}
