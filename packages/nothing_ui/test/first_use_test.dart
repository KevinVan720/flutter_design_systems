// What an app on the web draws once, unseen, so that its first menu is on time.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/first_use.dart';
import 'package:nothing_ui/src/parts/select.dart';

void main() {
  setUp(() => NothingFirstUse.isOn = true);
  tearDown(() => NothingFirstUse.isOn = false);

  final menu = find.byType(NothingMenuPanel);

  // Whether the menu is drawn in one of so many frames.
  Future<bool> drawn(WidgetTester tester, int frames) async {
    var seen = false;
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      seen = seen || menu.evaluate().isNotEmpty;
    }
    return seen;
  }

  testWidgets('it draws a menu too faint to be seen, and goes', (tester) async {
    await tester.pumpWidget(const NothingApp(home: Text('Today')));
    expect(menu, findsNothing);
    while (menu.evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final faint = tester.widget<Opacity>(
      find.ancestor(of: menu, matching: find.byType(Opacity)).last,
    );
    expect(faint.opacity, lessThan(0.005));
    expect(find.semantics.byLabel('A'), findsNothing);
    await tester.pumpAndSettle();
    expect(menu, findsNothing);
    expect(await drawn(tester, 60), isFalse);
  });

  testWidgets('it waits while a finger is at work', (tester) async {
    await tester.pumpWidget(const NothingApp(home: Text('Today')));
    await tester.tapAt(const Offset(200, 200));
    expect(await drawn(tester, 35), isFalse);
    expect(await drawn(tester, 60), isTrue);
    await tester.pumpAndSettle();
  });
}
