// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(hyperLoadFonts);
  testAvatarGroup(
    app: (child) => HyperApp(home: child),
    group: (people, size) => HyperAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          HyperAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
