part of '../stint_nothing.dart';

/// The pictures of dots over what a page says when it has nothing to show.
abstract final class _Pictures {
  static const search = NothingDotPicture([
    '.###.',
    '#...#',
    '...#.',
    '..#..',
    '.....',
    '..#..',
  ], dot: 7);

  static const check = NothingDotPicture([
    '.......#',
    '......##',
    '#....##.',
    '##..##..',
    '.####...',
    '..##....',
  ]);

  static const folder = NothingDotPicture([
    '.###.....',
    '#...####.',
    '#.......#',
    '#.......#',
    '#.......#',
    '#.......#',
    '.#######.',
  ]);

  static const clock = NothingDotPicture([
    '...###...',
    '.##...##.',
    '.#..#..#.',
    '#...#...#',
    '#...###.#',
    '#.......#',
    '.#.....#.',
    '.##...##.',
    '...###...',
  ]);

  static const chat = NothingDotPicture([
    '.#######.',
    '#.......#',
    '#.......#',
    '#.......#',
    '.#######.',
    '..##.....',
    '..#......',
  ]);

  static const warning = NothingDotPicture([
    '#',
    '#',
    '#',
    '#',
    '.',
    '#',
  ], dot: 8);

  static const person = NothingDotPicture([
    '..###..',
    '..###..',
    '..###..',
    '.......',
    '.#####.',
    '#######',
    '#######',
  ], dot: 6);
}
