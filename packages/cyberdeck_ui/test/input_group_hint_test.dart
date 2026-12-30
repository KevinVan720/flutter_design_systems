import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an empty input group shows its hint, and says it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const CyberdeckApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 320,
            child: CyberdeckInputGroup(
              labelText: 'Address',
              prefix: Text('https://'),
              hintText: 'domain',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hint = find.text('domain');
    expect(hint, findsOneWidget);
    final typed = tester.getRect(find.byType(EditableText));
    expect(tester.getRect(hint).left, moreOrLessEquals(typed.left, epsilon: 1));
    expect(
      tester.getRect(hint).center.dy,
      moreOrLessEquals(typed.center.dy, epsilon: 1),
    );
    expect(
      find.semantics.byPredicate((node) => node.label.contains('domain')),
      findsOne,
    );
    await tester.enterText(find.byType(EditableText), 'example');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(of: hint, matching: find.byType(AnimatedOpacity)),
          )
          .opacity,
      0,
    );
    handle.dispose();
  });
}
