// No part casts a shadow the web's engine blurs in passes of its own. It did so for
// every key, pill and recess, again in every frame of a scroll: up to 48 passes on a
// phone, where a page has time for a dozen.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Neumorphism', mostOnWeb: 0);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the everyday parts, ${brightness.name}', (tester) async {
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
        NeumorphicApp(
          theme: NeumorphicThemeData.light(),
          darkTheme: NeumorphicThemeData.dark(),
          brightness: brightness,
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                NeumorphicTextField(focusNode: field, labelText: 'Name'),
                NeumorphicButton(onPressed: () {}, child: const Text('Save')),
                NeumorphicButton(
                  onPressed: () {},
                  autofocus: true,
                  child: const Text('Send'),
                ),
                const NeumorphicButton(onPressed: null, child: Text('Later')),
                for (final on in [true, false]) ...[
                  NeumorphicSwitch(
                    value: on,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                  NeumorphicCheckbox(
                    value: on,
                    semanticLabel: 'Done',
                    onChanged: (_) {},
                  ),
                  NeumorphicChip(
                    label: const Text('Mine'),
                    selected: on,
                    onPressed: () {},
                  ),
                ],
                NeumorphicSlider(
                  value: 0.4,
                  semanticLabel: 'Volume',
                  onChanged: (_) {},
                ),
                const NeumorphicLinearProgressIndicator(
                  value: 0.6,
                  label: Text('Copied'),
                ),
                const NeumorphicCard(children: [Text('Today')]),
                const NeumorphicBadge(3),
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
