// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(comicLoadFonts);
  testAvatarGroup(
    app: (child) => ComicApp(home: child),
    group: (people, size) => ComicAvatarGroup(
      [
        for (final person in people)
          ComicAvatarGroupMember(person.initials, name: person.name),
      ],
      max: people.length - 2,
      size: size,
    ),
  );
}
