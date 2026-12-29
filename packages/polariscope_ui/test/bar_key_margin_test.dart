// A key with words at the end of a page's bar ends where the page does. The
// bar let every last key run into the page's margin, as an icon key does for
// the clear room round its sign, so a key drawn round its words stood outside
// the page.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _page(
  WidgetTester tester,
  Widget key, {
  required double width,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PolariscopeApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: PolariscopeAppBar(title: const Text('Garden'), actions: [key]),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

// The bar's name, in the look's own letters.
final _name = find.textContaining(RegExp(r'^garden$', caseSensitive: false));

void main() {
  void onPressed() {}
  final keys = <String, Widget>{
    'the main key': PolariscopeButton.primary(
      onPressed: onPressed,
      child: const Text('Add'),
    ),
    'a key': PolariscopeButton(onPressed: onPressed, child: const Text('Add')),
    'a key with a tooltip': PolariscopeTooltip(
      message: 'Write a new job down',
      child: PolariscopeButton(onPressed: onPressed, child: const Text('Add')),
    ),
  };
  for (final MapEntry(key: name, value: key) in keys.entries) {
    for (final width in [402.0, 834.0, 1440.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('$name at ${width.round()}, ${direction.name}', (
          tester,
        ) async {
          await _page(tester, key, width: width, direction: direction);
          final rtl = direction == TextDirection.rtl;
          // The name's margin, which is the page's.
          final name = tester.getRect(_name);
          final end = rtl ? width - name.right : name.left;
          final box = tester.getRect(find.byType(PolariscopeButton));
          expect(
            rtl ? box.left : width - box.right,
            moreOrLessEquals(end, epsilon: 0.5),
            reason: 'the key at $box',
          );
        });
      }
    }
  }

  testWidgets('words without a ground keep their room', (tester) async {
    await _page(
      tester,
      PolariscopeButton.text(onPressed: onPressed, child: const Text('Add')),
      width: 402,
    );
    final box = tester.getRect(find.byType(PolariscopeButton));
    expect(402 - box.right, lessThan(tester.getRect(_name).left - 4));
  });
}
