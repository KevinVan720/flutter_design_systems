import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
  loadFonts: brutalLoadFonts,
);
