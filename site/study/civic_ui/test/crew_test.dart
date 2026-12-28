import 'package:civic_ui/civic_ui.dart';
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  loadFonts: civicLoadFonts,
);
