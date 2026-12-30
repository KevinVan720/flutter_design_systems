// No part draws a shade or a glow that the web's engine blurs in passes of its own.
// It did so for every raised key and every well, again in every frame of a scroll.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import '../example/lib/presets/appliance_presets.dart';

const _check = DesignBlurCheck(label: 'Appliance', mostOnWeb: 0);

void main() {
  for (final (preset, brightness) in [
    for (final preset in appliancePresets)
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
        ApplianceApp(
          theme: preset.theme(Brightness.light),
          darkTheme: preset.theme(Brightness.dark),
          brightness: brightness,
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                ApplianceTextField(focusNode: field, labelText: 'Name'),
                ApplianceButton(onPressed: () {}, child: const Text('Save')),
                ApplianceButton(
                  onPressed: () {},
                  autofocus: true,
                  child: const Text('Send'),
                ),
                const ApplianceButton(onPressed: null, child: Text('Later')),
                for (final on in [true, false]) ...[
                  ApplianceSwitch(
                    value: on,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                  ApplianceCheckbox(
                    value: on,
                    semanticLabel: 'Done',
                    onChanged: (_) {},
                  ),
                  ApplianceChip(
                    const Text('Mine'),
                    selected: on,
                    onSelected: (_) {},
                  ),
                ],
                ApplianceSlider(
                  value: 0.4,
                  semanticLabel: 'Volume',
                  onChanged: (_) {},
                ),
                const ApplianceProgressBar(value: 0.6, semanticLabel: 'Copied'),
                const AppliancePanel(child: Text('Today')),
                const ApplianceBadge(Text('3')),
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
