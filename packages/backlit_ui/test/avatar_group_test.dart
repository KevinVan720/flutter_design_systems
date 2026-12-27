// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(backlitLoadFonts);
  testAvatarGroup(
    app: (child) => BacklitApp(home: child),
    group: (people, size) => BacklitAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          BacklitAvatar(
            initials: person.initials,
            semanticLabel: person.name,
            size: size,
          ),
      ],
    ),
  );
}
