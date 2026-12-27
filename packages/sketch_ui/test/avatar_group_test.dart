// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(sketchLoadFonts);
  testAvatarGroup(
    app: (child) => SketchApp(home: child),
    group: (people, size) => SketchAvatarGroup(
      max: people.length - 2,
      size: size,
      avatars: [for (final person in people) SketchAvatar(name: person.name)],
    ),
  );
}
