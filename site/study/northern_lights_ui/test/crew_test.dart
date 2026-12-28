import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintNorthernLights(launch: launch, repository: repository),
  loadFonts: auroraLoadFonts,
);
