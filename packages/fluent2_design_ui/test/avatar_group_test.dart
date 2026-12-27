// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(fluent2LoadFonts);
  testAvatarGroup(
    app: (child) => Fluent2App(home: child),
    group: (people, size) => Fluent2AvatarGroup(
      people: [for (final person in people) Fluent2AvatarPerson(person.name)],
      max: people.length - 1,
      size: size,
    ),
  );
}
