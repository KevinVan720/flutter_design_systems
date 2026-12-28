import 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  loadFonts: streamlineLoadFonts,
);
