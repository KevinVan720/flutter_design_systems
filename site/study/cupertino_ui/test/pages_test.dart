import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  loadFonts: loadSystemFont,
);
