import 'package:hyper_design_ui/hyper_design_ui.dart' show hyperLoadFonts;
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintHyperDesign(launch: launch, repository: repository),
  loadFonts: hyperLoadFonts,
);
