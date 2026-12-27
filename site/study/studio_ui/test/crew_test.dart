import 'package:studio_ui/studio_ui.dart' show studioLoadFonts;
import 'package:stint_studio/stint_studio.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintStudio(launch: launch, repository: repository),
  loadFonts: studioLoadFonts,
);
