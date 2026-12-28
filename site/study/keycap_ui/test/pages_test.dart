import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  loadFonts: keycapLoadFonts,
  sizesUnless: {
    '"The new names stay" stands -18': 'the notice itself stands in the middle; the key that closes it comes after its words',
    'KeycapField is 40 ("Delete':
        'the teammates in a field are tags with a key each, measured as fields',
  },
);
