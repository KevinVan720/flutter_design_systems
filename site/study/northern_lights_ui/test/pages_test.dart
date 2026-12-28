import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintNorthernLights(launch: launch, repository: repository),
  loadFonts: auroraLoadFonts,
  sizesUnless: {
    'AuroraButton is 32 ("Undo")':
        'the key in a notice is as low as the notice',
    'is 25 ("Cancel")': 'a sign without a ground has no height of its own',
    'words: "Undo" begins at': 'it comes after a sentence, and only by chance near the line of a name over it',
  },
);
