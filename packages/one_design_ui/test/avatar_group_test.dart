// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(oneLoadFonts);
  testAvatarGroup(
    app: (child) => OneApp(home: child),
    group: (people, size) => OneAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          OneAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
