import 'package:stint_lacquer/fonts.dart';
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: loadLacquerSiteFonts,
);
