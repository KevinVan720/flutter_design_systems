// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(lacquerLoadFonts);
  testAvatarGroup(
    app: (child) => LacquerApp(home: child),
    group: (people, size) => LacquerAvatarGroup(
      max: people.length - 2,
      size: size,
      avatars: [for (final person in people) LacquerAvatar(name: person.name)],
    ),
  );
}
