// The key of a tab bar that is held down has a heavier legend. Every key keeps
// the room of its own: where it did not, a press moved the keys beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  setUpAll(keycapLoadFonts);

  testWidgets('no key moves as another is held down', (tester) async {
    const names = ['Projects', 'Team', 'Report'];
    final theme = KeycapThemeData.light();
    var open = 0;
    await tester.pumpWidget(
      KeycapApp(
        theme: theme,
        darkTheme: theme,
        home: Align(
          alignment: Alignment.topLeft,
          child: StatefulBuilder(
            builder: (context, set) => KeycapTabBar<int>(
              tabs: [
                for (final (i, name) in names.indexed)
                  KeycapSegment(value: i, label: Text(name)),
              ],
              value: open,
              onChanged: (i) => set(() => open = i),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    List<Rect> places() => [
      for (final key in find.byType(AnimatedKeycapCap).evaluate())
        tester.getRect(find.byWidget(key.widget)),
    ];
    final before = places();
    expect(before, hasLength(3));
    for (final (i, name) in names.indexed.skip(1)) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(open, i);
      expect(places(), before);
    }
  });
}
