// Bitmaps from Pixelarticons (MIT, Gerrit Halfmann,
// https://github.com/halfmage/pixelarticons): its 24-unit SVGs drawn on a
// 2-unit grid, sampled at pixel centres into 12 x 12 bitmaps; the icons marked
// "our own" are drawn for pixel_art_ui. A new icon is sampled the same way.
part of 'icons.dart';

/// Pixel's icons, each 12 by 12 art pixels.
///
/// ```dart
/// const PixelIcon(PixelIcons.search)
/// ```
///
/// {@category Icons}
abstract final class PixelIcons {
  /// The icon `arrow-left` of Pixelarticons.
  static const PixelIconData back = PixelIconData('back', [
    '............',
    '............',
    '.....#......',
    '....##......',
    '...###......',
    '..##..####..',
    '...###......',
    '....##......',
    '.....#......',
    '............',
    '............',
    '............',
  ], directional: true);

  /// The icon `arrow-right` of Pixelarticons.
  static const PixelIconData forward = PixelIconData('forward', [
    '............',
    '............',
    '......#.....',
    '......##....',
    '......###...',
    '..####..##..',
    '......###...',
    '......##....',
    '......#.....',
    '............',
    '............',
    '............',
  ], directional: true);

  /// The icon `close` of Pixelarticons.
  static const PixelIconData close = PixelIconData('close', [
    '............',
    '............',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '....#.#.....',
    '...#...#....',
    '..#.....#...',
    '............',
    '............',
    '............',
  ]);

  /// The icon `menu` of Pixelarticons.
  static const PixelIconData menu = PixelIconData('menu', [
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '..########..',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
  ]);

  /// The icon `more-horizontal` of Pixelarticons.
  static const PixelIconData more = PixelIconData('more', [
    '............',
    '............',
    '............',
    '............',
    '.#...#...#..',
    '#.#.#.#.#.#.',
    '.#...#...#..',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `more-vertical` of Pixelarticons.
  static const PixelIconData moreV = PixelIconData('moreV', [
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
  ]);

  /// The icon `chevron-down` of Pixelarticons.
  static const PixelIconData expand = PixelIconData('expand', [
    '............',
    '............',
    '............',
    '............',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `chevron-up` of Pixelarticons.
  static const PixelIconData collapse = PixelIconData('collapse', [
    '............',
    '............',
    '............',
    '............',
    '.....#......',
    '....#.#.....',
    '...#...#....',
    '..#.....#...',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `chevron-left` of Pixelarticons.
  static const PixelIconData chevronStart = PixelIconData('chevronStart', [
    '............',
    '............',
    '.......#....',
    '......#.....',
    '.....#......',
    '....#.......',
    '.....#......',
    '......#.....',
    '.......#....',
    '............',
    '............',
    '............',
  ], directional: true);

  /// The icon `chevron-right` of Pixelarticons.
  static const PixelIconData chevronEnd = PixelIconData('chevronEnd', [
    '............',
    '............',
    '....#.......',
    '.....#......',
    '......#.....',
    '.......#....',
    '......#.....',
    '.....#......',
    '....#.......',
    '............',
    '............',
    '............',
  ], directional: true);

  /// The icon `check` of Pixelarticons.
  static const PixelIconData check = PixelIconData('check', [
    '............',
    '............',
    '............',
    '.........#..',
    '........#...',
    '.......#....',
    '..#...#.....',
    '...#.#......',
    '....#.......',
    '............',
    '............',
    '............',
  ]);

  /// The icon `minus` of Pixelarticons.
  static const PixelIconData indeterminate = PixelIconData('indeterminate', [
    '............',
    '............',
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `search` of Pixelarticons.
  static const PixelIconData search = PixelIconData('search', [
    '............',
    '...####.....',
    '..#....#....',
    '.#......#...',
    '.#......#...',
    '.#......#...',
    '.#......#...',
    '..#....#....',
    '...####.#...',
    '.........#..',
    '..........#.',
    '............',
  ]);

  /// The icon `calendar` of Pixelarticons.
  static const PixelIconData calendar = PixelIconData('calendar', [
    '............',
    '...#...#....',
    '..#######...',
    '.#.......#..',
    '.#########..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '..#######...',
    '............',
  ]);

  /// The icon `clock` of Pixelarticons.
  static const PixelIconData clock = PixelIconData('clock', [
    '............',
    '...######...',
    '..#......#..',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#....#...#.',
    '.#.....#..#.',
    '.#........#.',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// The icon `eye` of Pixelarticons.
  static const PixelIconData reveal = PixelIconData('reveal', [
    '............',
    '............',
    '....####....',
    '..##....##..',
    '.#...##...#.',
    '#...##.#...#',
    '#...####...#',
    '.#...##...#.',
    '..##....##..',
    '....####....',
    '............',
    '............',
  ]);

  /// The icon `eye-off` of Pixelarticons.
  static const PixelIconData conceal = PixelIconData('conceal', [
    '............',
    '.#..........',
    '..#..###....',
    '..##....##..',
    '.#..#.#...#.',
    '#...##.#...#',
    '#...###....#',
    '.#...###..#.',
    '..##....#...',
    '....####.#..',
    '..........#.',
    '............',
  ]);

  /// The icon `arrow-up` of Pixelarticons.
  static const PixelIconData sortAscending = PixelIconData('sortAscending', [
    '............',
    '............',
    '.....#......',
    '....###.....',
    '...##.##....',
    '..###.###...',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '............',
    '............',
  ]);

  /// The icon `arrow-down` of Pixelarticons.
  static const PixelIconData sortDescending = PixelIconData('sortDescending', [
    '............',
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '..#######...',
    '...#####....',
    '....###.....',
    '.....#......',
    '............',
    '............',
  ]);

  /// The icon `sort-vertical` of Pixelarticons.
  static const PixelIconData sortable = PixelIconData('sortable', [
    '............',
    '............',
    '...#....#...',
    '..###...#...',
    '.#####..#...',
    '...#....#...',
    '...#....#...',
    '...#..#####.',
    '...#...###..',
    '...#....#...',
    '............',
    '............',
  ]);

  /// Six dots, for the handle of something that can be dragged.
  static const PixelIconData dragHandle = PixelIconData('dragHandle', [
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '............',
    '............',
  ]);

  /// The icon `plus` of Pixelarticons.
  static const PixelIconData add = PixelIconData('add', [
    '............',
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '..########..',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '............',
    '............',
  ]);

  /// The icon `minus` of Pixelarticons.
  static const PixelIconData remove = PixelIconData('remove', [
    '............',
    '............',
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `upload` of Pixelarticons.
  static const PixelIconData upload = PixelIconData('upload', [
    '............',
    '.....#......',
    '....###.....',
    '...#####....',
    '.....#......',
    '.....#......',
    '.....#......',
    '.#...#...#..',
    '.#.......#..',
    '..#######...',
    '............',
    '............',
  ]);

  /// The icon `download` of Pixelarticons.
  static const PixelIconData download = PixelIconData('download', [
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '...##.##....',
    '....###.....',
    '.#...#...#..',
    '.#.......#..',
    '..#######...',
    '............',
    '............',
  ]);

  /// The icon `loader` of Pixelarticons.
  static const PixelIconData busy = PixelIconData('busy', [
    '............',
    '.....#......',
    '..#..#..#...',
    '...#.#.#....',
    '............',
    '.###....###.',
    '............',
    '...#...#....',
    '..#..#..#...',
    '.....#......',
    '.....#......',
    '............',
  ]);

  /// The icon `info-box` of Pixelarticons.
  static const PixelIconData info = PixelIconData('info', [
    '............',
    '..########..',
    '.#........#.',
    '.#...#....#.',
    '.#........#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// The icon `checkbox-on` of Pixelarticons.
  static const PixelIconData success = PixelIconData('success', [
    '............',
    '..########..',
    '.#........#.',
    '.#........#.',
    '.#.....#..#.',
    '.#....#...#.',
    '.#.#.#....#.',
    '.#..#.....#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// The icon `warning-diamond` of Pixelarticons.
  static const PixelIconData warning = PixelIconData('warning', [
    '............',
    '.....##.....',
    '....#..#....',
    '...#.#..#...',
    '..#..#...#..',
    '.#...#....#.',
    '.#........#.',
    '..#..#...#..',
    '...#....#...',
    '....#..#....',
    '.....##.....',
    '............',
  ]);

  /// The icon `square-alert` of Pixelarticons.
  static const PixelIconData error = PixelIconData('error', [
    '............',
    '..########..',
    '.#........#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#........#.',
    '.#...#....#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// The icon `home` of Pixelarticons.
  static const PixelIconData home = PixelIconData('home', [
    '............',
    '.....##.....',
    '....#..#....',
    '...#....#...',
    '..#......#..',
    '.#........#.',
    '.#...##...#.',
    '.#..#..#..#.',
    '.#..#..#..#.',
    '.#..#..#..#.',
    '..########..',
    '............',
  ]);

  /// A list with checkboxes, for tasks.
  static const PixelIconData tasks = PixelIconData('tasks', [
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
  ], directional: true);

  /// The icon `bulletlist` of Pixelarticons.
  static const PixelIconData list = PixelIconData('list', [
    '............',
    '............',
    '..#..######.',
    '.#.#........',
    '..#..####...',
    '............',
    '..#..######.',
    '.#.#........',
    '..#..####...',
    '............',
    '............',
    '............',
  ], directional: true);

  /// The icon `sliders-horizontal` of Pixelarticons, standing upright.
  static const PixelIconData sliders = PixelIconData('sliders', [
    '............',
    '..#..#...#..',
    '..#..#...#..',
    '..#.###..#..',
    '..#......#..',
    '.....#...#..',
    '.###.#......',
    '..#..#..###.',
    '..#..#...#..',
    '..#..#...#..',
    '..#..#...#..',
    '............',
  ]);

  /// The icon `sliders-horizontal` of Pixelarticons.
  static const PixelIconData settings = PixelIconData('settings', [
    '............',
    '......#.....',
    '.####.#####.',
    '......#.....',
    '...#........',
    '.###.######.',
    '...#........',
    '............',
    '.......#....',
    '.#####.####.',
    '.......#....',
    '............',
  ]);

  /// The icon `settings-cog` of Pixelarticons.
  static const PixelIconData gear = PixelIconData('gear', [
    '....###.....',
    '.##.#.#.###.',
    '.#.##.##..#.',
    '..#......#..',
    '###..##..###',
    '#...#..#...#',
    '###.#..#.###',
    '..#..##..#..',
    '.#........#.',
    '.#.##.##..#.',
    '.##.#.#.###.',
    '....###.....',
  ]);

  /// The icon `play` of Pixelarticons.
  static const PixelIconData play = PixelIconData('play', [
    '............',
    '...#........',
    '...##.......',
    '...#.#......',
    '...#..#.....',
    '...#...#....',
    '...#..#.....',
    '...#.#......',
    '...##.......',
    '...#........',
    '............',
    '............',
  ]);

  /// The icon `stop` of Pixelarticons.
  static const PixelIconData stop = PixelIconData('stop', [
    '............',
    '............',
    '..########..',
    '..#......#..',
    '..#......#..',
    '..#..##..#..',
    '..#..##..#..',
    '..#......#..',
    '..#......#..',
    '..########..',
    '............',
    '............',
  ]);

  /// The icon `pause` of Pixelarticons.
  static const PixelIconData pause = PixelIconData('pause', [
    '............',
    '............',
    '..###.###...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..###.###...',
    '............',
    '............',
  ]);

  /// The icon `arrows-horizontal` of Pixelarticons.
  static const PixelIconData swap = PixelIconData('swap', [
    '............',
    '............',
    '............',
    '..#.....#...',
    '.##.....##..',
    '#####.#####.',
    '.##.....##..',
    '..#.....#...',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// The icon `comment` of Pixelarticons.
  static const PixelIconData comment = PixelIconData('comment', [
    '............',
    '..########..',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '..#######.#.',
    '.........##.',
    '..........#.',
    '............',
  ]);

  /// The icon `user` of Pixelarticons.
  static const PixelIconData user = PixelIconData('user', [
    '............',
    '....###.....',
    '...#...#....',
    '...#...#....',
    '...#...#....',
    '....###.....',
    '............',
    '....####....',
    '...#....#...',
    '..#......#..',
    '..#......#..',
    '............',
  ]);

  /// The icon `users` of Pixelarticons.
  static const PixelIconData users = PixelIconData('users', [
    '............',
    '..###..##...',
    '.#...#...#..',
    '.#...#...#..',
    '.#...#...#..',
    '..###..##...',
    '............',
    '..####..##..',
    '.#....#...#.',
    '#......#...#',
    '#......#...#',
    '............',
  ]);

  /// The icon `bell` of Pixelarticons.
  static const PixelIconData bell = PixelIconData('bell', [
    '............',
    '....###.....',
    '...#...#....',
    '..#.....#...',
    '..#.....#...',
    '..#.....#...',
    '.#.......#..',
    '.#########..',
    '............',
    '....#..#....',
    '.....##.....',
    '............',
  ]);

  /// The icon `trash` of Pixelarticons.
  static const PixelIconData trash = PixelIconData('trash', [
    '............',
    '....###.....',
    '...#...#....',
    '.##########.',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// The icon `pencil` of Pixelarticons.
  static const PixelIconData edit = PixelIconData('edit', [
    '............',
    '.......#....',
    '......#.#...',
    '.....#.#.#..',
    '....#...#.#.',
    '...#..#..#..',
    '..#..#..#...',
    '.#..#..#....',
    '.##...#.....',
    '.###.#......',
    '.####.......',
    '............',
  ]);

  /// The icon `star` of Pixelarticons.
  static const PixelIconData star = PixelIconData('star', [
    '.....#......',
    '....#.#.....',
    '....#.#.....',
    '####...####.',
    '#.........#.',
    '.#.......#..',
    '..#.....#...',
    '..#.....#...',
    '.#...##..#..',
    '.#..#..#.#..',
    '.###....##..',
    '............',
  ]);

  /// The icon `heart` of Pixelarticons.
  static const PixelIconData heart = PixelIconData('heart', [
    '............',
    '..##...##...',
    '.#..#.#..#..',
    '#....#....#.',
    '#.........#.',
    '#.........#.',
    '.#.......#..',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '............',
  ]);

  /// The icon `filter` of Pixelarticons.
  static const PixelIconData filter = PixelIconData('filter', [
    '............',
    '.#########..',
    '.#.......#..',
    '.#.......#..',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '....#.#.....',
    '....#.#.....',
    '....#.#.....',
    '....##......',
    '............',
  ]);

  /// The icon `save` of Pixelarticons.
  static const PixelIconData save = PixelIconData('save', [
    '............',
    '..#######...',
    '.#.......#..',
    '.#.###....#.',
    '.#.###....#.',
    '.#........#.',
    '.#..####..#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '..########..',
    '............',
  ]);

  /// The icon `mail` of Pixelarticons.
  static const PixelIconData mail = PixelIconData('mail', [
    '............',
    '............',
    '..########..',
    '.#........#.',
    '.#.#....#.#.',
    '.#..#..#..#.',
    '.#...##...#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
    '............',
  ]);

  /// The icon `lock` of Pixelarticons.
  static const PixelIconData lock = PixelIconData('lock', [
    '............',
    '....###.....',
    '...#...#....',
    '...#...#....',
    '..#######...',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '..#######...',
    '............',
  ]);

  /// The icon `folder` of Pixelarticons.
  static const PixelIconData folder = PixelIconData('folder', [
    '............',
    '............',
    '..###.......',
    '.#...#####..',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
    '............',
  ]);

  /// The icon `file` of Pixelarticons.
  static const PixelIconData file = PixelIconData('file', [
    '............',
    '...#####....',
    '..#...#.#...',
    '..#...#..#..',
    '..#...####..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// A picture, for a file that is an image.
  static const PixelIconData image = PixelIconData('image', [
    '............',
    '.##########.',
    '.#........#.',
    '.#.....##.#.',
    '.#.....##.#.',
    '.#........#.',
    '.#........#.',
    '.#...#....#.',
    '.#..###..##.',
    '.#.########.',
    '.##########.',
    '............',
  ]);

  /// A page with lines of text, for a document.
  static const PixelIconData document = PixelIconData('document', [
    '............',
    '...#####....',
    '..#...#.#...',
    '..#...#..#..',
    '..#...####..',
    '..#......#..',
    '..#.####.#..',
    '..#......#..',
    '..#.####.#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// The icon `chart-bar-big` of Pixelarticons.
  static const PixelIconData chart = PixelIconData('chart', [
    '............',
    '.#..#####...',
    '.#.#.....#..',
    '.#..#####...',
    '.#..........',
    '.#..####....',
    '.#.#....#...',
    '.#.#....#...',
    '.#..####....',
    '.#..........',
    '..#########.',
    '............',
  ]);

  /// The icon `moon` of Pixelarticons.
  static const PixelIconData moon = PixelIconData('moon', [
    '............',
    '...####.....',
    '..#..#......',
    '.#..#.......',
    '.#..#.......',
    '.#..#.....#.',
    '.#...#...##.',
    '.#....###.#.',
    '..#.......#.',
    '...#.....#..',
    '....#####...',
    '............',
  ]);

  /// The icon `sun` of Pixelarticons.
  static const PixelIconData sun = PixelIconData('sun', [
    '............',
    '.....#......',
    '..#.....#...',
    '....###.....',
    '...#...#....',
    '.#.#...#.##.',
    '...#...#....',
    '....###.....',
    '..#.....#...',
    '.....#......',
    '.....#......',
    '............',
  ]);

  /// The icon `zap` of Pixelarticons.
  static const PixelIconData zap = PixelIconData('zap', [
    '......#.....',
    '.....##.....',
    '....#.#.....',
    '...#..#.....',
    '..#...#####.',
    '.#........#.',
    '.#####...#..',
    '.....#..#...',
    '.....#.#....',
    '.....##.....',
    '.....#......',
    '............',
  ]);

  /// The icon `flag` of Pixelarticons.
  static const PixelIconData flag = PixelIconData('flag', [
    '............',
    '..#.........',
    '..########..',
    '..#.....#...',
    '..#....#....',
    '..#.....#...',
    '..########..',
    '..#.........',
    '..#.........',
    '..#.........',
    '..#.........',
    '............',
  ]);

  /// The icon `link` of Pixelarticons.
  static const PixelIconData link = PixelIconData('link', [
    '............',
    '............',
    '............',
    '..###.####..',
    '.#........#.',
    '.#.#####..#.',
    '.#........#.',
    '.#........#.',
    '..###.####..',
    '............',
    '............',
    '............',
  ]);

  /// The command key of a Mac.
  static const PixelIconData command = PixelIconData('command', [
    '............',
    '.##.....##..',
    '#..#...#..#.',
    '#..#...#..#.',
    '.########...',
    '...#...#....',
    '...#...#....',
    '.########...',
    '#..#...#..#.',
    '#..#...#..#.',
    '.##.....##..',
    '............',
  ]);

  /// The icon `reload` of Pixelarticons.
  static const PixelIconData refresh = PixelIconData('refresh', [
    '............',
    '.......#....',
    '.......##...',
    '..########..',
    '.#.....##...',
    '.#.....#..#.',
    '....#.....#.',
    '...##.....#.',
    '..########..',
    '...##.......',
    '....#.......',
    '............',
  ]);

  /// The icon `logout` of Pixelarticons.
  static const PixelIconData logOut = PixelIconData('logOut', [
    '............',
    '...######...',
    '..#......#..',
    '..#....#....',
    '..#....##...',
    '..#.######..',
    '..#....##...',
    '..#....#....',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ], directional: true);

  /// The icon `hash` of Pixelarticons.
  static const PixelIconData hash = PixelIconData('hash', [
    '............',
    '....#..#....',
    '....#..#....',
    '....#..#....',
    '.#########..',
    '....#..#....',
    '....#..#....',
    '.#########..',
    '...#..#.....',
    '...#..#.....',
    '............',
    '............',
  ]);

  /// A crossed-out cloud, for when there is no connection.
  static const PixelIconData offline = PixelIconData('offline', [
    '#...........',
    '.#..........',
    '..#.###.....',
    '...#...#....',
    '.##.#...##..',
    '#....#....#.',
    '#.....#....#',
    '#......#...#',
    '.#######.##.',
    '.........#..',
    '..........#.',
    '...........#',
  ]);

  /// All icons by their names.
  static const Map<String, PixelIconData> all = {
    'back': back,
    'forward': forward,
    'close': close,
    'menu': menu,
    'more': more,
    'moreV': moreV,
    'expand': expand,
    'collapse': collapse,
    'chevronStart': chevronStart,
    'chevronEnd': chevronEnd,
    'check': check,
    'indeterminate': indeterminate,
    'search': search,
    'calendar': calendar,
    'clock': clock,
    'reveal': reveal,
    'conceal': conceal,
    'sortAscending': sortAscending,
    'sortDescending': sortDescending,
    'sortable': sortable,
    'dragHandle': dragHandle,
    'add': add,
    'remove': remove,
    'upload': upload,
    'download': download,
    'busy': busy,
    'info': info,
    'success': success,
    'warning': warning,
    'error': error,
    'home': home,
    'tasks': tasks,
    'list': list,
    'sliders': sliders,
    'settings': settings,
    'gear': gear,
    'play': play,
    'stop': stop,
    'pause': pause,
    'swap': swap,
    'comment': comment,
    'user': user,
    'users': users,
    'bell': bell,
    'trash': trash,
    'edit': edit,
    'star': star,
    'heart': heart,
    'filter': filter,
    'save': save,
    'mail': mail,
    'lock': lock,
    'folder': folder,
    'file': file,
    'image': image,
    'document': document,
    'chart': chart,
    'moon': moon,
    'sun': sun,
    'zap': zap,
    'flag': flag,
    'link': link,
    'command': command,
    'refresh': refresh,
    'logOut': logOut,
    'hash': hash,
    'offline': offline,
  };
}
