// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(retroDesktopLoadFonts);
  testAvatarGroup(
    app: (child) => RetroDesktopApp(home: child),
    group: (people, size) => RetroDesktopAvatarGroup(
      children: [
        for (final person in people)
          RetroDesktopAvatar(person.initials, size: size),
      ],
    ),
  );
}
