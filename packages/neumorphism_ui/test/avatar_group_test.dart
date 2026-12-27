// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(neumorphicLoadFonts);
  testAvatarGroup(
    app: (child) => NeumorphicApp(home: child),
    group: (people, size) => NeumorphicAvatarGroup(
      [
        for (final person in people)
          NeumorphicFace(person.initials, name: person.name),
      ],
      most: people.length - 2,
      size: size,
    ),
  );
}
