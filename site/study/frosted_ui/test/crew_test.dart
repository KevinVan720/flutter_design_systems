import 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintFrosted(launch: launch, repository: repository),
  loadFonts: frostedLoadFonts,
);
