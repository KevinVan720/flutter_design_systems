import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  testWidgets('a line over the talk while some of it has gone up', (
    tester,
  ) async {
    const color = Color(0xFF336699);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget page(double height) => Directionality(
      textDirection: TextDirection.ltr,
      child: TalkRule(
        color: color,
        talk: SingleChildScrollView(
          controller: scroll,
          child: SizedBox(height: height),
        ),
      ),
    );
    final line = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == color,
    );

    await tester.pumpWidget(page(2000));
    expect(line, findsNothing);
    scroll.jumpTo(40);
    await tester.pump();
    expect(tester.getRect(line), const Rect.fromLTWH(0, 0, 800, 1));
    scroll.jumpTo(0);
    await tester.pump();
    expect(line, findsNothing);

    // A new, short talk has nothing above its edge.
    scroll.jumpTo(40);
    await tester.pump();
    expect(line, findsOneWidget);
    await tester.pumpWidget(page(100));
    await tester.pump();
    await tester.pump();
    expect(line, findsNothing);
  });
}
