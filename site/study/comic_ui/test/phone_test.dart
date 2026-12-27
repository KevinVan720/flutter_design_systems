import 'package:stint_comic/stint_comic.dart';
import 'package:comic_ui/comic_ui.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintComic(launch: launch, repository: repository),
    loadFonts: comicLoadFonts,
  );
}
