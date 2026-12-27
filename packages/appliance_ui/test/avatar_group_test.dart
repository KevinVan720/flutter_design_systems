// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(applianceLoadFonts);
  testAvatarGroup(
    app: (child) => ApplianceApp(home: child),
    group: (people, size) => ApplianceAvatarGroup(
      names: [for (final person in people) person.name],
      max: people.length - 1,
      size: size,
    ),
  );
}
