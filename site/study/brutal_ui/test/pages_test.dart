import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
  loadFonts: brutalLoadFonts,
  sizesUnless: {
    for (final sign in ['Search or ask', 'New'])
      'row: "$sign" is':
          'the cells of a bar are all as high as the bar: what differs is how '
          'far their signs reach down to its rule',
    'stands -27 beside the middle':
        'its Close stands after Undo: the frame of all three is in the middle',
    for (final at in [88, 264])
      'cards begin at $at':
          'rows go to the sheet\'s edge, where the rule of a place meets the '
          'rule beside it',
    for (final keys in [
      'BrutalButton is 46',
      '"Search tasks" is 48 high beside',
    ])
      keys:
          'the rule under a button and its hard shadow are one black: the edge '
          'between them shows only where it lies between two points',
    'BrutalIconButton with a sign is 44 ("Cancel")':
        'Cancel has no frame: what is measured is the field it stands in',
    'marks have their middle at 297.5': 'a file stands in its folder',
  },
);
