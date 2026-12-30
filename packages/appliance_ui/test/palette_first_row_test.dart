// A command palette opens on its first command with a quiet fill, as the
// pointer's row has; the lamp and the underline come with the arrow keys.
import 'dart:ui' show PointerDeviceKind;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _commands = ['New list', 'Add a timer', 'Open settings'];

Color? _ground(WidgetTester tester, String words) => tester
    .widget<AnimatedApplianceSurface>(
      find
          .ancestor(
            of: find.text(words),
            matching: find.byType(AnimatedApplianceSurface),
          )
          .first,
    )
    .decoration
    .top;

List<String> _underlined(WidgetTester tester) => [
  for (final words in _commands)
    if (tester.widget<Text>(find.text(words)).style!.decoration ==
        TextDecoration.underline)
      words,
];

void main() {
  setUpAll(applianceLoadFonts);

  for (final inRoute in [false, true]) {
    testWidgets('the first command of a palette ${inRoute ? 'over' : 'in'} '
        'the page is quiet until an arrow key', (tester) async {
      final commands = [
        for (final words in _commands)
          RawCommand(label: words, onPressed: () {}),
      ];
      await tester.pumpWidget(
        ApplianceApp(
          brightness: Brightness.light,
          home: Builder(
            builder: (context) => inRoute
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showApplianceCommandPalette(
                      context: context,
                      commands: commands,
                    ),
                    child: const Center(child: Text('Open')),
                  )
                : ApplianceCommandPalette(commands: commands, autofocus: true),
          ),
        ),
      );
      if (inRoute) await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(_underlined(tester), isEmpty);
      final quiet = _ground(tester, _commands[0]);
      expect(quiet!.a, greaterThan(0));
      expect(_ground(tester, _commands[1])!.a, 0);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text(_commands[2])));
      await tester.pumpAndSettle();
      expect(_ground(tester, _commands[2]), quiet);
      expect(_ground(tester, _commands[0])!.a, 0);
      expect(_underlined(tester), isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_underlined(tester), [_commands[1]]);
      expect(_ground(tester, _commands[1]), isNot(quiet));
      expect(_ground(tester, _commands[2])!.a, 0);
    });
  }
}
