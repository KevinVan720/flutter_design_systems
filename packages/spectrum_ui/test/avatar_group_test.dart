// No letter of a name lies under the next face of a group, at any size and any text size.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/avatar_group.dart';

void main() {
  setUpAll(spectrumLoadFonts);
  testAvatarGroup(
    app: (child) => SpectrumApp(home: child),
    group: (people, size) => SpectrumAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [
        for (final person in people)
          SpectrumAvatar(initials: person.initials, size: size),
      ],
    ),
  );
}
