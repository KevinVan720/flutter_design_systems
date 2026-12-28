import 'package:nothing_ui/nothing_ui.dart' show nothingLoadFonts;
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  loadFonts: nothingLoadFonts,
  // The system's own sizes. What is as large as its square has the width's.
  roles: (width) => {
    'the hours of the day, in dots': (
      switch (width) {
        < 600 => 63.4,
        < 900 => 63.6,
        _ => 97.9,
      },
      const {400},
    ),
    'the time on the dial': (
      switch (width) {
        < 600 => 21.4,
        < 900 => 21.5,
        _ => 32.1,
      },
      const {300},
    ),
    'the hours of the week': (40, const {400}),
    'a page\'s name': (width < 600 ? 28.8 : 35.6, const {400}),
    'a total': (28.8, const {400}),
    'a page one went into': (22, const {400}),
    'a sheet\'s name': (24, const {400}),
    'a square\'s figure, and Stint': (26, const {400}),
    'how long, in dots': (20, const {400}),
    'the time beside a page, and a sum': (19, const {300, 500}),
    'a name': (18, const {400, 500}),
    'a heading': (17.8, const {500}),
    'what one reads': (15.4, const {400, 500, 600}),
    'a notice, and how long one speaks': (15, const {300, 400, 500}),
    'a second line, and a key': (14, const {400, 500}),
    'a note': (13, const {400}),
    'a square\'s label': (11, const {400}),
  },
);
