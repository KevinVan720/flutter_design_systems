import 'package:clay_ui/clay_ui.dart';
import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintClay(launch: launch, repository: repository),
  loadFonts: clayLoadFonts,
);
