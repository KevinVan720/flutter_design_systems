import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
  loadFonts: loadStintFluent2Fonts,
);
