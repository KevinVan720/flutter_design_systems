import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
  loadFonts: sketchLoadFonts,
);
