// An unchosen tab has a line under it only while the pointer is on it. At rest
// it drew one in the theme's transparent stroke, which a theme for high
// contrast sets to a colour one sees.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

const _stroke = Color(0xFF00AA00);

void main() {
  testWidgets('no line at rest, one under the pointer', (tester) async {
    final base = Fluent2ThemeData.lapis();
    await tester.pumpWidget(
      Fluent2App(
        light: base.copyWith(
          colors: Fluent2Colors.fromMap({
            ...base.colors.toMap(),
            'transparentStroke': _stroke,
          }),
        ),
        home: Center(
          child: Fluent2TabList(
            tabs: const [Text('Day'), Text('Week')],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Finder lines(Color color) => find.descendant(
      of: find.byType(Fluent2TabList),
      matching: find.byWidgetPredicate(
        (widget) => switch (widget) {
          DecoratedBox(:final BoxDecoration decoration) =>
            decoration.color == color && decoration.border == null,
          _ => false,
        },
      ),
    );
    expect(lines(_stroke), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Week').last));
    await tester.pumpAndSettle();
    expect(lines(base.colors.neutralStroke1Hover), findsOneWidget);
  });
}
