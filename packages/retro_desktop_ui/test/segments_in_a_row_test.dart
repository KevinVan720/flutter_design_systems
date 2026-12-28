// Segments stand in one row as long as their words fit it: of one width, else each
// as wide as its own words.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  setUpAll(retroDesktopLoadFonts);

  Future<List<Rect>> rows(WidgetTester tester, double width) async {
    const names = ['To do', 'In work', 'Needs you', 'Done'];
    await tester.pumpWidget(
      RetroDesktopApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: RetroDesktopSegmentedButton<int>(
              label: const Text('Stage'),
              showLabel: false,
              segments: [
                for (final (i, name) in names.indexed)
                  RetroDesktopButtonSegment(i, name),
              ],
              value: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    return [for (final name in names) tester.getRect(find.text(name))];
  }

  testWidgets('in a row down to a small phone', (tester) async {
    for (final width in [480.0, 351.0, 330.0]) {
      final words = await rows(tester, width);
      expect({for (final word in words) word.center.dy}, hasLength(1));
      for (final word in words) {
        expect(word.height, words.first.height, reason: '$width');
      }
    }
  });

  testWidgets('under each other where the words do not fit', (tester) async {
    final words = await rows(tester, 180);
    expect({for (final word in words) word.center.dy}, hasLength(4));
  });
}
