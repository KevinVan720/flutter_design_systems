import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintPixelArt(launch: launch, repository: repository),
  loadFonts: pixelLoadFonts,
);
