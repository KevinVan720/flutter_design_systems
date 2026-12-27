import 'package:stint_gloss/fonts.dart';
import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintGloss(launch: launch, repository: repository),
  loadFonts: loadGlossSiteFonts,
);
