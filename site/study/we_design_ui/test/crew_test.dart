import 'package:stint_we_design/fonts.dart';
import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  loadFonts: loadWeDesignSiteFonts,
);
