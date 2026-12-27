// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(frostedLoadFonts);
  testAvatarGroup(
    app: (child) => FrostedApp(home: child),
    group: (people, size) => FrostedAvatarGroup(
      [for (final person in people) person.name],
      max: people.length - 2,
      size: size,
    ),
  );
}
