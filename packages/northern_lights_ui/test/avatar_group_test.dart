// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(auroraLoadFonts);
  testAvatarGroup(
    app: (child) => AuroraApp(home: child),
    group: (people, size) => AuroraAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          AuroraAvatar(
            initials: person.initials,
            semanticLabel: person.name,
            size: size,
          ),
      ],
    ),
  );
}
