import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _face = Key('face');

Widget _menu(List<FrostedMenuItem<String>> items, ValueChanged<String> pick) =>
    FrostedApp(
      debugShowCheckedModeBanner: false,
      home: Center(
        child: FrostedMenu<String>(items: items, onSelected: pick),
      ),
    );

void main() {
  testWidgets('a menu item draws the widget it is given', (tester) async {
    final semantics = tester.ensureSemantics();
    String? picked;
    await tester.pumpWidget(
      _menu([
        const FrostedMenuItem(
          'ada',
          Row(
            children: [
              SizedBox.square(key: _face, dimension: 20),
              Flexible(child: Text('Ada Lovelace')),
            ],
          ),
          semanticLabel: 'Ada',
        ),
        const FrostedMenuItem('bo', Row(children: [Text('Bo Lind')])),
      ], (value) => picked = value),
    );
    expect(find.byKey(_face), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Ada Lovelace')).getSemanticsData().label,
      'Ada',
      reason: 'the name it is given',
    );
    expect(
      tester.getSemantics(find.text('Bo Lind')).getSemanticsData().label,
      'Bo Lind',
    );
    await tester.tap(find.text('Bo Lind'));
    expect(picked, 'bo');
    semantics.dispose();
  });

  testWidgets('a sign stands before the words, in the check’s column where no '
      'item needs one', (tester) async {
    Future<(Rect, Rect)> laidOut({required bool checked}) async {
      await tester.pumpWidget(
        _menu([
          FrostedMenuItem(
            'ada',
            const Text('Ada Lovelace'),
            leading: const SizedBox.square(key: _face, dimension: 20),
            checked: checked,
          ),
          const FrostedMenuItem('bo', Text('Bo Lind')),
        ], (_) {}),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byKey(_face)),
        tester.getRect(find.text('Ada Lovelace')),
      );
    }

    final (face, words) = await laidOut(checked: false);
    expect(face.right, lessThan(words.left));
    expect((face.center.dy - words.center.dy).abs(), lessThan(3));
    final (beside, _) = await laidOut(checked: true);
    expect(beside.left, greaterThan(face.left), reason: 'after the check');
  });

  testWidgets('typing finds an item by the name it is given', (tester) async {
    String? picked;
    await tester.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Builder(
            builder: (anchor) => FrostedButton(
              onPressed: () async => picked = await FrostedMenu.show<String>(
                anchor,
                items: const [
                  FrostedMenuItem('ada', Text('Ada Lovelace')),
                  FrostedMenuItem(
                    'bo',
                    Row(children: [Text('B. Lind')]),
                    semanticLabel: 'Lind',
                  ),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(picked, 'bo');
  });
}
