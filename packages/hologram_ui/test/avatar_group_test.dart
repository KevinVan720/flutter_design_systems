// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(hologramLoadFonts);
  testAvatarGroup(
    app: (child) => HologramApp(home: child),
    group: (people, size) => HologramAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          HologramAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
