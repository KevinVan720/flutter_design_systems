// The stat tile's example in the design systems whose tiles stand in a row: side
// by side they are equally high and their figures have one size, and where there
// is no room they stand one under another.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawStatValue;

import 'package:design_system_examples/appliance/theme.dart' as appliance;
import 'package:design_system_examples/components/stat-tile/appliance/read_weekly_figures.dart'
    as appliance_stats;
import 'package:design_system_examples/brutal/theme.dart' as brutal;
import 'package:design_system_examples/components/stat-tile/brutal/read_weekly_figures.dart'
    as brutal_stats;
import 'package:design_system_examples/carbon/theme.dart' as carbon;
import 'package:design_system_examples/components/stat-tile/carbon/read_weekly_figures.dart'
    as carbon_stats;
import 'package:design_system_examples/civic/theme.dart' as civic;
import 'package:design_system_examples/components/stat-tile/civic/read_weekly_figures.dart'
    as civic_stats;
import 'package:design_system_examples/clay/theme.dart' as clay;
import 'package:design_system_examples/components/stat-tile/clay/read_weekly_figures.dart'
    as clay_stats;
import 'package:design_system_examples/comic/theme.dart' as comic;
import 'package:design_system_examples/components/stat-tile/comic/read_weekly_figures.dart'
    as comic_stats;
import 'package:design_system_examples/cyberdeck/theme.dart' as cyberdeck;
import 'package:design_system_examples/components/stat-tile/cyberdeck/read_weekly_figures.dart'
    as cyberdeck_stats;
import 'package:design_system_examples/fluent2/theme.dart' as fluent2;
import 'package:design_system_examples/components/stat-tile/fluent2/read_weekly_figures.dart'
    as fluent2_stats;
import 'package:design_system_examples/frosted/theme.dart' as frosted;
import 'package:design_system_examples/components/stat-tile/frosted/read_weekly_figures.dart'
    as frosted_stats;
import 'package:design_system_examples/gloss/theme.dart' as gloss;
import 'package:design_system_examples/components/stat-tile/gloss/read_weekly_figures.dart'
    as gloss_stats;
import 'package:design_system_examples/hologram/theme.dart' as hologram;
import 'package:design_system_examples/components/stat-tile/hologram/read_weekly_figures.dart'
    as hologram_stats;
import 'package:design_system_examples/keycap/theme.dart' as keycap;
import 'package:design_system_examples/components/stat-tile/keycap/read_weekly_figures.dart'
    as keycap_stats;
import 'package:design_system_examples/lacquer/theme.dart' as lacquer;
import 'package:design_system_examples/components/stat-tile/lacquer/read_weekly_figures.dart'
    as lacquer_stats;
import 'package:design_system_examples/ledger/theme.dart' as ledger;
import 'package:design_system_examples/components/stat-tile/ledger/read_weekly_figures.dart'
    as ledger_stats;
import 'package:design_system_examples/liquid_glass/theme.dart' as liquid_glass;
import 'package:design_system_examples/components/stat-tile/liquid_glass/read_weekly_figures.dart'
    as liquid_glass_stats;
import 'package:design_system_examples/material_expressive/theme.dart'
    as material_expressive;
import 'package:design_system_examples/components/stat-tile/material_expressive/read_weekly_figures.dart'
    as material_expressive_stats;
import 'package:design_system_examples/minimal/theme.dart' as minimal;
import 'package:design_system_examples/components/stat-tile/minimal/read_weekly_figures.dart'
    as minimal_stats;
import 'package:design_system_examples/neumorphism/theme.dart' as neumorphism;
import 'package:design_system_examples/components/stat-tile/neumorphism/read_weekly_figures.dart'
    as neumorphism_stats;
import 'package:design_system_examples/pixel_art/theme.dart' as pixel_art;
import 'package:design_system_examples/components/stat-tile/pixel_art/read_weekly_figures.dart'
    as pixel_art_stats;
import 'package:design_system_examples/polariscope/theme.dart' as polariscope;
import 'package:design_system_examples/components/stat-tile/polariscope/read_weekly_figures.dart'
    as polariscope_stats;
import 'package:design_system_examples/retro_desktop/theme.dart'
    as retro_desktop;
import 'package:design_system_examples/components/stat-tile/retro_desktop/read_weekly_figures.dart'
    as retro_desktop_stats;
import 'package:design_system_examples/sketch/theme.dart' as sketch;
import 'package:design_system_examples/components/stat-tile/sketch/read_weekly_figures.dart'
    as sketch_stats;
import 'package:design_system_examples/streamline/theme.dart' as streamline;
import 'package:design_system_examples/components/stat-tile/streamline/read_weekly_figures.dart'
    as streamline_stats;
import 'package:design_system_examples/studio/theme.dart' as studio;
import 'package:design_system_examples/components/stat-tile/studio/read_weekly_figures.dart'
    as studio_stats;
import 'package:design_system_examples/terminal/theme.dart' as terminal;
import 'package:design_system_examples/components/stat-tile/terminal/read_weekly_figures.dart'
    as terminal_stats;

typedef _Wrap = Widget Function(
  Brightness,
  String?,
  String?,
  GlobalKey<NavigatorState>,
  TransitionBuilder,
  Widget,
);

const _looks = <String, (_Wrap, Widget)>{
  'appliance': (appliance.wrapLook, appliance_stats.ReadWeeklyFigures()),
  'brutal': (brutal.wrapLook, brutal_stats.ReadWeeklyFigures()),
  'carbon': (carbon.wrapLook, carbon_stats.ReadWeeklyFigures()),
  'civic': (civic.wrapLook, civic_stats.ReadWeeklyFigures()),
  'clay': (clay.wrapLook, clay_stats.ReadWeeklyFigures()),
  'comic': (comic.wrapLook, comic_stats.ReadWeeklyFigures()),
  'cyberdeck': (cyberdeck.wrapLook, cyberdeck_stats.ReadWeeklyFigures()),
  'fluent2': (fluent2.wrapLook, fluent2_stats.ReadWeeklyFigures()),
  'frosted': (frosted.wrapLook, frosted_stats.ReadWeeklyFigures()),
  'gloss': (gloss.wrapLook, gloss_stats.ReadWeeklyFigures()),
  'hologram': (hologram.wrapLook, hologram_stats.ReadWeeklyFigures()),
  'keycap': (keycap.wrapLook, keycap_stats.ReadWeeklyFigures()),
  'lacquer': (lacquer.wrapLook, lacquer_stats.ReadWeeklyFigures()),
  'ledger': (ledger.wrapLook, ledger_stats.ReadWeeklyFigures()),
  'liquid_glass': (
    liquid_glass.wrapLook,
    liquid_glass_stats.ReadWeeklyFigures(),
  ),
  'material_expressive': (
    material_expressive.wrapLook,
    material_expressive_stats.ReadWeeklyFigures(),
  ),
  'minimal': (minimal.wrapLook, minimal_stats.ReadWeeklyFigures()),
  'neumorphism': (neumorphism.wrapLook, neumorphism_stats.ReadWeeklyFigures()),
  'pixel_art': (pixel_art.wrapLook, pixel_art_stats.ReadWeeklyFigures()),
  'polariscope': (polariscope.wrapLook, polariscope_stats.ReadWeeklyFigures()),
  'retro_desktop': (
    retro_desktop.wrapLook,
    retro_desktop_stats.ReadWeeklyFigures(),
  ),
  'sketch': (sketch.wrapLook, sketch_stats.ReadWeeklyFigures()),
  'streamline': (streamline.wrapLook, streamline_stats.ReadWeeklyFigures()),
  'studio': (studio.wrapLook, studio_stats.ReadWeeklyFigures()),
  'terminal': (terminal.wrapLook, terminal_stats.ReadWeeklyFigures()),
};

final _tile = RegExp(r'^(?!Raw)\w*(Stat|StatTile|KeyFigure)$');

void main() {
  for (final MapEntry(key: look, value: (wrap, example)) in _looks.entries) {
    for (final (width, beside) in [
      (700.0, true),
      // Pixel's digits are wide: its tiles stand side by side from 640 on.
      (530.0, look != 'pixel_art'),
      (358.0, false),
    ]) {
      testWidgets('$look: the tiles agree, $width wide', (tester) async {
        tester.view
          ..physicalSize = Size(width + 40, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          wrap(
            Brightness.light,
            null,
            null,
            GlobalKey<NavigatorState>(),
            (context, child) => child!,
            Center(
              child: SizedBox(width: width, child: example),
            ),
          ),
        );
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(tester.takeException(), isNull);
        final tiles = find.byWidgetPredicate(
          (widget) => _tile.hasMatch('${widget.runtimeType}'),
        );
        expect(tiles, findsNWidgets(3));
        final at = [for (var i = 0; i < 3; i++) tester.getRect(tiles.at(i))];
        final figures = [
          for (var i = 0; i < 3; i++)
            if (find
                    .descendant(
                      of: tiles.at(i),
                      matching: find.byType(RawStatValue),
                    )
                    .evaluate()
                case final value when value.isNotEmpty)
              tester.getRect(find.byWidget(value.first.widget)).height,
        ];
        for (var i = 1; i < 3; i++) {
          if (beside) {
            expect(at[i].top, moreOrLessEquals(at[0].top, epsilon: .5));
            expect(at[i].bottom, moreOrLessEquals(at[0].bottom, epsilon: .5));
            expect(at[i].left, greaterThan(at[i - 1].right));
          } else {
            expect(at[i].left, moreOrLessEquals(at[0].left, epsilon: .5));
            expect(at[i].right, moreOrLessEquals(at[0].right, epsilon: .5));
            expect(at[i].top, greaterThan(at[i - 1].bottom));
          }
        }
        if (beside && figures.isNotEmpty) {
          expect(figures, hasLength(3));
          for (final height in figures) {
            expect(height, moreOrLessEquals(figures.first, epsilon: .5));
          }
        }
      });
    }
  }
}
