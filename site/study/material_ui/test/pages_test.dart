import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintMaterial(launch: launch, repository: repository),
  loadFonts: loadRoboto,
);
