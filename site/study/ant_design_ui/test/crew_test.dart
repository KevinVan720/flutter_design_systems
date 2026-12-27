import 'package:stint_ant_design/fonts.dart';
import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintAntDesign(launch: launch, repository: repository),
  loadFonts: loadAntDesignSiteFonts,
);
