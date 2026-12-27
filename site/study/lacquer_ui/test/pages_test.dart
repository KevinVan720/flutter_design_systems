import 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: lacquerLoadFonts,
);
