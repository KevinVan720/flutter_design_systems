import 'package:nothing_ui/nothing_ui.dart' show nothingLoadFonts;
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  loadFonts: nothingLoadFonts,
);
