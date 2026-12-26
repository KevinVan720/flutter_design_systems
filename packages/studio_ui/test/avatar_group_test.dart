// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(studioLoadFonts);
  testAvatarGroup(
    app: (child) => StudioApp(home: child),
    group: (people, size) => StudioAvatarGroup(
      names: [for (final person in people) person.name],
      max: people.length - 2,
      size: size,
    ),
  );
}
