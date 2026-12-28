import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_backlit/stint_backlit.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintBacklit(launch: launch, repository: repository),
  loadFonts: backlitLoadFonts,
);
