import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintNeumorphism(launch: launch, repository: repository),
  loadFonts: neumorphicLoadFonts,
);
