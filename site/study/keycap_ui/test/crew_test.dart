import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  loadFonts: keycapLoadFonts,
);
