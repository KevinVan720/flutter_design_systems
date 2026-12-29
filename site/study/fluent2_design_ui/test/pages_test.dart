import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
  loadFonts: loadStintFluent2Fonts,
  sizesUnless: const {
    'between "The new names stay" and "Undo"':
        "on a phone Fluent's toast runs from gutter to gutter",
    'beside the middle of the page':
        "on a desktop Fluent's toasts stand at the window's bottom end",
    'beside "Projects" of 20': "a page's views stand in the line of its name",
    'beside "Time" of 20': "a page's views stand in the line of its name",
  },
  switchesUnless: const {
    '2560: a project, to':
        "what belongs to a project stands beside its talk only, at the window's "
        'end, and each view in the middle of the room it has',
  },
  fold: 'Collapse navigation',
  roles: (width) => {
    'the running time': const (40, {600}),
    'a sum': const (32, {600}),
    if (width < 600) ...const {
      'a page': (24, {600}),
      'a sheet': (20, {600}),
      'words, a question, a key': (16, {400, 600}),
      'a second line': (14, {400, 600}),
      'small': (12, {400, 600}),
    } else ...const {
      'a page': (20, {600}),
      'a part of a page': (16, {600}),
      'words, a question, a key': (14, {400, 600}),
      'a second line, small': (12, {400, 600}),
      'a count on a tab': (10, {600}),
    },
  },
);
