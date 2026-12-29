// An open list stands on its field, also where the field moves after it opened: a
// page that is still sliding in as the field is pressed, a window that gets
// another size. The list kept the place the field had at the press.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  Widget select() => FrostedSelect<int>(
    labelText: 'Stage',
    value: 1,
    onChanged: (_) {},
    options: const [
      FrostedSelectOption(1, Text('To do')),
      FrostedSelectOption(2, Text('In work')),
    ],
  );

  void expectOnField(WidgetTester tester) {
    final field = tester.getRect(find.byType(FrostedPressable).first);
    final list = tester.getRect(find.byType(FrostedMenu<int>));
    expect(list.left, moreOrLessEquals(field.left));
    expect(list.right, moreOrLessEquals(field.right));
    expect(list.top, inInclusiveRange(field.bottom, field.bottom + 8));
  }

  testWidgets('a field on a page that slides in', (tester) async {
    await tester.pumpWidget(
      FrostedApp(
        home: Center(
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(begin: const Offset(24, 0), end: Offset.zero),
            duration: const Duration(milliseconds: 600),
            builder: (context, at, child) =>
                Transform.translate(offset: at, child: child),
            child: SizedBox(width: 300, child: select()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('To do'));
    await tester.pumpAndSettle();
    expectOnField(tester);
  });

  testWidgets('a window that gets another size', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 600);
    await tester.pumpWidget(
      FrostedApp(
        home: Center(child: SizedBox(width: 300, child: select())),
      ),
    );
    await tester.tap(find.text('To do'));
    await tester.pumpAndSettle();
    expectOnField(tester);
    tester.view.physicalSize = const Size(1000, 700);
    await tester.pumpAndSettle();
    expectOnField(tester);
  });
}
