import 'package:stint_we_design/fonts.dart';
import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  loadFonts: loadWeDesignSiteFonts,
  sizesUnless: const {
    'row: "Switch task" is 25 high':
        'the running task itself is the way to another: two lines of words, '
        'with no ground of their own',
    'WeIconButton with a sign is 24 ("More")':
        "a sign in a bar has no ground of its own; the field's is read for the "
        "microphone's, and the key that sends is a filled one",
  },
);
