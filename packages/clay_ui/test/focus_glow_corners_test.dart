// The glow round what has the focus has the corners of a style's own shape, as far
// out as it reaches, and square ones round a square part. In a theme with very round
// corners the row under a pointer keeps inside its card and its list.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/select_beside_combobox.dart';
import 'package:ui_core_test/ui_core_test.dart';

// Clay's own corners [times] as round.
ClayThemeData _round(double times, [Brightness brightness = Brightness.light]) {
  final own = brightness == Brightness.dark
      ? ClayThemeData.dark()
      : ClayThemeData.light();
  return own.copyWith(
    shapeScheme: own.shapeScheme.copyWith(
      corners: own.shapeScheme.corners.scaled(times),
    ),
  );
}

void main() {
  for (final times in const [1.0, 1.35, 1.5]) {
    testWidgets(
      'a row of a card with corners of ${24 * times} keeps inside it',
      (tester) async {
        await tester.pumpWidget(
          ClayApp(
            debugShowCheckedModeBanner: false,
            // Where its rows are lowest.
            theme: _round(times).copyWith(density: ClayDensity.compact),
            home: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 24,
                  children: [
                    const ClayAccordion<int>(
                      children: [
                        ClayDisclosure(
                          value: 0,
                          title: Text('Delivery'),
                          child: Text('Two days'),
                        ),
                        ClayDisclosure(
                          value: 1,
                          title: Text('Payment'),
                          child: Text('By card'),
                        ),
                      ],
                    ),
                    ClayGroup(
                      children: [
                        ClayListTile(title: const Text('Wi-Fi'), onTap: () {}),
                        ClayListTile(title: const Text('Sound'), onTap: () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          await tester.runDesignCheck(const DesignEdgeShapeCheck()),
          hasNoDesignProblems,
        );
      },
    );
  }
  // The list of a select, a combobox and a menu, and a palette, in the roundest.
  testRowCorners(
    app: (brightness, home) => ClayApp(
      debugShowCheckedModeBanner: false,
      theme: _round(1.5, brightness),
      home: home,
    ),
    lists: {
      'a select': (options) => ClaySelect<String>(
        items: [
          for (final option in options)
            ClaySelectItem(value: option, label: Text(option)),
        ],
        value: options[1],
        onChanged: (_) {},
      ),
      'a combobox': (options) => ClayCombobox<String>(
        options: options,
        value: options[1],
        onSelected: (_) {},
      ),
      'a menu': (actions) => ClayMenu(
        items: [
          for (final action in actions)
            ClayMenuItem(label: Text(action), onPressed: () {}),
        ],
        builder: (context, toggle, isOpen) =>
            ClayButton(onPressed: toggle, child: const Text('More')),
      ),
    },
    palette: (context, commands) => showClayCommandPalette(
      context,
      commands: [
        for (final command in commands)
          ClayCommand(label: command, onPressed: () {}),
      ],
    ),
  );

  for (final (name, shape) in const [
    ('square', RoundedRectangleBorder()),
    (
      'rounded',
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    (
      'cut',
      BeveledRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  ]) {
    testWidgets('the glow round a $name part has its corners', (tester) async {
      final style = ClayStyle.from(shape: shape);
      await tester.pumpWidget(
        ClayApp(
          debugShowCheckedModeBanner: false,
          theme: ClayThemeData.light().copyWith(
            buttonStyle: style,
            textFieldStyle: style,
            selectStyle: style,
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  ClayButton(onPressed: () {}, child: const Text('Save')),
                  const ClayTextField(labelText: 'Name'),
                  ClaySelect<int>(
                    labelText: 'Days',
                    items: const [ClaySelectItem(value: 1, label: Text('One'))],
                    value: 1,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
