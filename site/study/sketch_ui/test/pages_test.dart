import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
  loadFonts: sketchLoadFonts,
  sizesUnless: const {
    // The hand is set a third larger than the print to look as large.
    '"Undo" is 20': 'the hand looks as large as the print beside it',
    '"Plate 7" is': 'the hand looks as large as the print beside it',
    'SketchButton is 43': 'a line drawn by hand wanders by a point',
    'SketchField is 47': 'a line drawn by hand wanders by a point',
    'high beside "Find missing hours"':
        'a line drawn by hand wanders by a point',
    '"Add files"': 'the button in the place for files is a small one',
    '0h" is': 'an empty day is a line and its name, which is read',
    '("Tally")': 'the notice lies over that row',
    'stay" stands -19': 'the key that shuts it stands at its end',
  },
);
