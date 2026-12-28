// The hard bands inside a round well and a socket are boxes. Drawn as an outline
// with a hole, each cost the web's engine a picture as large as the card, again
// in every frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  final theme = KeycapThemeData.light();
  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    KeycapApp(
      theme: theme,
      darkTheme: theme,
      home: Center(child: child),
    ),
  );
  RenderObject painted(WidgetTester tester, Finder part) => tester.renderObject(
    find.descendant(of: part, matching: find.byType(CustomPaint)).first,
  );

  testWidgets('a well', (tester) async {
    await show(
      tester,
      const KeycapWell(page: true, child: SizedBox(width: 300, height: 200)),
    );
    final well = painted(tester, find.byType(KeycapWell));
    expect(
      well,
      paints
        ..drrect()
        ..drrect(),
    );
    expect(well, paintsExactlyCountTimes(#drawPath, 0));
  });

  testWidgets('a socket in a card', (tester) async {
    await show(
      tester,
      KeycapCard(
        child: KeycapButton(onPressed: () {}, child: const Text('Keep')),
      ),
    );
    expect(
      painted(tester, find.byType(AnimatedKeycapCap)),
      paints
        ..drrect()
        ..drrect(),
    );
  });
}
