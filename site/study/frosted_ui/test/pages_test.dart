import 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintFrosted(launch: launch, repository: repository),
  loadFonts: frostedLoadFonts,
);
