// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(brutalLoadFonts);
  testAvatarGroup(
    app: (child) => BrutalApp(home: child),
    group: (people, size) => BrutalAvatarGroup(
      max: people.length - 2,
      size: size,
      avatars: [for (final person in people) BrutalAvatar(name: person.name)],
    ),
  );
}
