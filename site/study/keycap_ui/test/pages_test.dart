import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  loadFonts: keycapLoadFonts,
  sizesUnless: {
    '"The new names stay" stands -18': 'the notice itself stands in the middle; the key that closes it comes after its words',
    'KeycapField is 3':
        'the teammates in a field are tags with a key each, measured as fields',
    'KeycapField with a sign is 3':
        'the same, with a tag alone in the last row',
    '"Delete Pin" is 3': 'the same tag, measured beside its field',
  },
  fieldGlow: (
    5,
    'the shadow of the key beside it falls away from the light, to its end',
  ),
);
