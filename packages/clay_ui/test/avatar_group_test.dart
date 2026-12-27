// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(clayLoadFonts);
  testAvatarGroup(
    app: (child) => ClayApp(home: child),
    group: (people, size) => ClayAvatarGroup(
      max: people.length - 2,
      size: size,
      avatars: [for (final person in people) ClayAvatar(name: person.name)],
    ),
  );
}
