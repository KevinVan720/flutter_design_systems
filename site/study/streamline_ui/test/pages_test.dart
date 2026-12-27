import 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/pages.dart';

const _shade = 'its bezel throws a shade of 2 round it, which the check reads';
const _bare = 'a flat key has no face: the check reads its sign for one';

void main() => checkPages(
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  loadFonts: streamlineLoadFonts,
  fieldInset: const {
    402: (-2, _shade),
    834: (-2, _shade),
    1440: (-2, _shade),
    1920: (-2, _shade),
  },
  sizesUnless: const {
    'StreamlineIconButton with a sign': _bare,
    '"Search or ask" is 29 high': _bare,
    'high beside "Close"': _bare,
    '"UNDO" is 12.5 beside':
        'engraved capitals, set a step smaller to look as large as the words',
    'StreamlineTextField with a sign':
        'the key that opens a list stands within its field',
    '("Attachments")': 'the place to drop files is no row of their list',
    '"step-free-route.jpg"': 'a picture is read by what is in it',
    '"15h 45m of 20h, Hours this week"':
        'its card is pressed as a whole, and its shade read as its edge',
  },
);
