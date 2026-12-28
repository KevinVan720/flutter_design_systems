import 'package:comic_ui/comic_ui.dart';
import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintComic(launch: launch, repository: repository),
  loadFonts: comicLoadFonts,
  roles: (width) => {
    'a figure alone': (60, {400}),
    'a figure among others': (40, {400}),
    'the page': (width < 1000 ? 26 : 34, {400}),
    'a sheet, an empty page': (28, {400}),
    'a heading': (24, {400}),
    'a smaller heading': (20, {400}),
    'a button': (18, {400}),
    'words': (16, {400, 500, 600, 700, 800}),
    'what is said under them': (14, {600, 700, 800}),
    'a caption, a count': (12, {800}),
  },
  sizesUnless: const {
    'ComicButton is 44':
        'one height: its shadow reads deeper on paper than on ink',
  },
);
