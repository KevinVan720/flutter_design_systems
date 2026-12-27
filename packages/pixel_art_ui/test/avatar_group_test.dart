// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(pixelLoadFonts);
  testAvatarGroup(
    app: (child) => PixelApp(home: child),
    group: (people, size) => PixelAvatarGroup(
      max: people.length - 2,
      size: size.round(),
      children: [
        for (final person in people)
          PixelAvatar(initials: person.initials, size: size.round()),
      ],
    ),
  );
}
