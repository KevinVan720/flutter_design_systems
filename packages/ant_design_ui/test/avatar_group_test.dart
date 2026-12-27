// No letter of a name lies under the next face of a group, at any size and any
// text size.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/avatar_group.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);
  testAvatarGroup(
    app: (child) => AntApp(home: child),
    group: (people, size) => AntAvatarGroup(
      max: people.length - 2,
      dimension: size,
      children: [
        for (final person in people)
          AntAvatar(initials: person.initials, dimension: size),
      ],
    ),
  );
}
