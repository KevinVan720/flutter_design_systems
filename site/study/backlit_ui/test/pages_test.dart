import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_backlit/stint_backlit.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintBacklit(launch: launch, repository: repository),
  loadFonts: backlitLoadFonts,
  sizesUnless: {
    'BacklitButton is 36 ("Undo")':
        'the key in a notice is as low as the notice',
    '"The new names stay" stands -12.5': 'the notice itself stands in the middle; the key that closes it comes after its words',
    'words: "Undo" begins at': 'it comes after a sentence, and only by chance near the line of a name over it',
  },
);
