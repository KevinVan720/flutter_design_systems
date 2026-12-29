// Avatars of one size have as many letters, whoever they are: a narrow IP
// doesn't keep two where a wide MR has room for one.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  setUpAll(pixelLoadFonts);

  for (final (size, letters) in [(14, 1), (18, 1), (20, 2), (28, 2)]) {
    testWidgets('avatars of $size have $letters', (tester) async {
      const names = ['IP', 'MR', 'SO', 'NH', 'MM'];
      await tester.pumpWidget(
        PixelApp(
          home: Row(
            children: [
              for (final name in names) PixelAvatar(initials: name, size: size),
            ],
          ),
        ),
      );
      final shown = [
        for (final text in tester.widgetList<Text>(
          find.descendant(
            of: find.byType(PixelAvatar),
            matching: find.byType(Text),
          ),
        ))
          text.data,
      ];
      expect(shown, [for (final name in names) name.substring(0, letters)]);
    });
  }
}
