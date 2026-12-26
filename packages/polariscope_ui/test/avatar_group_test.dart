// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(polariscopeLoadFonts);
  testAvatarGroup(
    app: (child) => PolariscopeApp(home: child),
    group: (people, size) => PolariscopeAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          PolariscopeAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
