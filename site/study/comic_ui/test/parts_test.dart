import 'package:comic_ui/comic_ui.dart' show comicLoadFonts;
import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  plainDots: true,
  loadFonts: comicLoadFonts,
  app: (launch, repository) =>
      StintComic(launch: launch, repository: repository),
);
