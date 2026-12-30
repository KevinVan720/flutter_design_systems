// No part draws a shadow or a pool of polish that the web's engine blurs in passes of
// its own. It did so for every shadow round a stepped or cut outline, again in every
// frame of a scroll.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerScale, RawCorners;
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Art Deco', mostOnWeb: 0);

LacquerThemeData _plain(Brightness brightness) => LacquerThemeData(
  colors: brightness == Brightness.dark
      ? LacquerColors.dark
      : LacquerColors.light,
);

// Round cards in a light of their own.
LacquerThemeData _lit(Brightness brightness) {
  final plain = _plain(brightness);
  return LacquerThemeData(
    colors: plain.colors,
    shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 1,
        small: 2,
        medium: 18,
        large: 24,
        extraLarge: 28,
      ),
    ),
  ).copyWith(
    cardStyle: const LacquerStyle(
      shadows: WidgetStatePropertyAll([
        BoxShadow(color: Color(0x61FF7043), blurRadius: 18),
      ]),
    ),
    buttonStyle: const LacquerStyle(
      corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
    ),
  );
}

void main() {
  for (final (name, theme, brightness) in [
    for (final (name, theme) in [('as it comes', _plain), ('lit', _lit)])
      for (final brightness in Brightness.values) (name, theme, brightness),
  ]) {
    testWidgets('the everyday parts, $name, ${brightness.name}', (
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
        LacquerApp(
          theme: theme(brightness),
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                LacquerTextField(focusNode: field, labelText: 'Name'),
                LacquerButton(onPressed: () {}, child: const Text('Save')),
                LacquerButton(
                  onPressed: () {},
                  autofocus: true,
                  child: const Text('Send'),
                ),
                const LacquerButton(onPressed: null, child: Text('Later')),
                for (final on in [true, false]) ...[
                  LacquerSwitch(
                    value: on,
                    semanticLabel: 'Alerts',
                    onChanged: (_) {},
                  ),
                  LacquerCheckbox(
                    value: on,
                    semanticLabel: 'Done',
                    onChanged: (_) {},
                  ),
                  LacquerChip(
                    label: const Text('Mine'),
                    selected: on,
                    onSelected: (_) {},
                  ),
                ],
                LacquerSlider(
                  value: 0.4,
                  semanticLabel: 'Volume',
                  onChanged: (_) {},
                ),
                const LacquerProgressBar(value: 0.6, semanticLabel: 'Copied'),
                const LacquerCard(child: Text('Today')),
                const LacquerBadge(count: 3),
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
        tester.getCenter(find.byType(LacquerButton).first),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      await held.up();
      await tester.pumpAndSettle();
    });
  }
}
