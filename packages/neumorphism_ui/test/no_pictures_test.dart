// What is drawn round and inside a part is drawn with boxes, circles, arcs and nets of points.
// Any other outline costs the web's engine a picture as large as the part, again
// in every frame a page scrolls.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child) =>
      tester.pumpWidget(NeumorphicApp(home: Center(child: child)));

  testWidgets("a dial's moat and its arc", (tester) async {
    await show(
      tester,
      const NeumorphicMiniDial(value: 40, figure: '40', live: true),
    );
    final dial = tester.renderObject(
      find
          .descendant(
            of: find.byType(NeumorphicMiniDial),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    // The light and the shade inside the moat are nets of points, with no blur and no
    // layer.
    final drawn = <Symbol>[];
    expect(
      dial,
      paints..everything((method, arguments) {
        drawn.add(method);
        return method != #saveLayer &&
            arguments.whereType<Paint>().every((p) => p.maskFilter == null);
      }),
    );
    expect(drawn, containsAll([#drawVertices, #drawArc]));
  });

  testWidgets('the relief under a pointer', (tester) async {
    await show(
      tester,
      NeumorphicButton(onPressed: () {}, child: const Text('Stop')),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(NeumorphicButton)));
    await tester.pumpAndSettle();
    expect(
      find.byType(NeumorphicButton),
      paintsExactlyCountTimes(#clipPath, 0),
    );
  });
}
