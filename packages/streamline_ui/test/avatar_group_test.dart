// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(streamlineLoadFonts);
  testAvatarGroup(
    app: (child) => StreamlineApp(home: child),
    group: (people, size) => StreamlineAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          StreamlineAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
