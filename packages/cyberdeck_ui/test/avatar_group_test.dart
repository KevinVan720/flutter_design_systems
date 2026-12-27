// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(cyberdeckLoadFonts);
  testAvatarGroup(
    app: (child) => CyberdeckApp(home: child),
    group: (people, size) => CyberdeckAvatarGroup(
      size: size,
      overflowCount: 2,
      avatars: [
        for (final person in people.take(5))
          CyberdeckAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
