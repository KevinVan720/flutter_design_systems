// The glow of a chart's marks is not one the web's engine blurs in passes of its own.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Gloss', mostOnWeb: 0);

Map<String, Widget> _parts() => {
  'a donut': const GlossPieChart(
    semanticLabel: 'Storage',
    slices: [
      GlossSlice('Photos', 40),
      GlossSlice('Music', 25),
      GlossSlice('Mail', 12),
    ],
  ),
};

Widget _page(Widget part, Brightness brightness) => GlossApp(
  theme: GlossThemeData.light(),
  darkTheme: GlossThemeData.dark(),
  brightness: brightness,
  home: Center(child: SizedBox(width: 320, child: part)),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts().entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(1206, 1500)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_page(part, brightness));
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        // One picked by a finger, and by the keys.
        await tester.tapAt(
          tester.getCenter(find.byWidget(part)) + const Offset(40, -40),
        );
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      });
    }
  }
}
