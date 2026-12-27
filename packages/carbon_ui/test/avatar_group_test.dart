// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(carbonLoadFonts);
  testAvatarGroup(
    app: (child) => CarbonApp(home: child),
    group: (people, size) => CarbonAvatarGroup(
      max: people.length - 2,
      size: size,
      avatars: [for (final person in people) CarbonAvatar(name: person.name)],
    ),
  );
}
