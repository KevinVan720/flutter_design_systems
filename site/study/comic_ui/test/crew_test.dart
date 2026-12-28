import 'package:comic_ui/comic_ui.dart';
import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintComic(launch: launch, repository: repository),
  loadFonts: comicLoadFonts,
);
