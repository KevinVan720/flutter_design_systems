// A person's picture in a menu's row keeps its shape: the room for a sign is
// 18, a picture is wider.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  testWidgets("a menu's pictures are round, its words on one edge", (
    tester,
  ) async {
    await tester.pumpWidget(
      HologramApp(
        home: Center(
          child: HologramMenu(
            entries: [
              for (final name in ['Ana', 'Ben'])
                RawMenuEntry(
                  label: name,
                  leading: HologramAvatar(initials: name[0], size: 24),
                  onPressed: () {},
                ),
              RawMenuEntry(label: 'Nobody', onPressed: () {}),
            ],
            builder: (context, anchor) => HologramButton(
              onPressed: anchor.toggle,
              child: const Text('Give to'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Give to'));
    await tester.pumpAndSettle();
    for (final picture in find.byType(HologramAvatar).evaluate()) {
      expect(picture.size, const Size(24, 24));
    }
    expect(
      tester.getRect(find.text('Ben')).left,
      tester.getRect(find.text('Ana')).left,
    );
  });
}
