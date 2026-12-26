// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(minimalLoadFonts);
  testAvatarGroup(
    app: (child) => MinimalApp(home: child),
    group: (people, size) => MinimalAvatarGroup(
      [for (final person in people) person.name],
      max: people.length - 2,
      size: size,
    ),
  );
}
