// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(civicLoadFonts);
  testAvatarGroup(
    app: (child) => CivicApp(home: child),
    group: (people, size) => CivicAvatarGroup(
      names: [for (final person in people) person.name],
      max: people.length - 2,
      size: size,
    ),
  );
}
