import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/well.dart';
import '../../theme.dart';
import '../avatar/avatar.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// The colours for a [Fluent2IconTile] or a category.
enum Fluent2Hue {
  /// The brand colour.
  brand,

  /// Grey.
  neutral,

  /// Dark red.
  darkRed,

  /// Cranberry.
  cranberry,

  /// Red.
  red,

  /// Pumpkin.
  pumpkin,

  /// Peach.
  peach,

  /// Marigold.
  marigold,

  /// Gold.
  gold,

  /// Brass.
  brass,

  /// Brown.
  brown,

  /// Forest green.
  forest,

  /// Seafoam green.
  seafoam,

  /// Dark green.
  darkGreen,

  /// Light teal.
  lightTeal,

  /// Teal.
  teal,

  /// Steel blue.
  steel,

  /// Blue.
  blue,

  /// Royal blue.
  royalBlue,

  /// Cornflower blue.
  cornflower,

  /// Navy blue.
  navy,

  /// Lavender.
  lavender,

  /// Purple.
  purple,

  /// Grape.
  grape,

  /// Lilac.
  lilac,

  /// Pink.
  pink,

  /// Magenta.
  magenta,

  /// Plum.
  plum,

  /// Beige.
  beige,

  /// Mink.
  mink,

  /// Platinum.
  platinum,

  /// Anchor, a dark grey.
  anchor;

  /// The background and the icon's colour in [t].
  (Color fill, Color ink) of(Fluent2ThemeData t) {
    final s = t.sharedColors;
    return switch (this) {
      // The brand tint a shade deeper where the page would swallow it.
      brand => (fluent2BrandWell(t), t.colors.brandForeground2),
      // Fluent's grey laid over the ground, so a neutral tile shows on the
      // tinted page as on a card.
      neutral => (fluent2Well(t), t.colors.neutralForeground3),
      darkRed => (s.paletteDarkRedBackground2, s.paletteDarkRedForeground2),
      cranberry => (
        s.paletteCranberryBackground2,
        s.paletteCranberryForeground2,
      ),
      red => (s.paletteRedBackground2, s.paletteRedForeground2),
      pumpkin => (s.palettePumpkinBackground2, s.palettePumpkinForeground2),
      peach => (s.palettePeachBackground2, s.palettePeachForeground2),
      marigold => (s.paletteMarigoldBackground2, s.paletteMarigoldForeground2),
      gold => (s.paletteGoldBackground2, s.paletteGoldForeground2),
      brass => (s.paletteBrassBackground2, s.paletteBrassForeground2),
      brown => (s.paletteBrownBackground2, s.paletteBrownForeground2),
      forest => (s.paletteForestBackground2, s.paletteForestForeground2),
      seafoam => (s.paletteSeafoamBackground2, s.paletteSeafoamForeground2),
      darkGreen => (
        s.paletteDarkGreenBackground2,
        s.paletteDarkGreenForeground2,
      ),
      lightTeal => (
        s.paletteLightTealBackground2,
        s.paletteLightTealForeground2,
      ),
      teal => (s.paletteTealBackground2, s.paletteTealForeground2),
      steel => (s.paletteSteelBackground2, s.paletteSteelForeground2),
      blue => (s.paletteBlueBackground2, s.paletteBlueForeground2),
      royalBlue => (
        s.paletteRoyalBlueBackground2,
        s.paletteRoyalBlueForeground2,
      ),
      cornflower => (
        s.paletteCornflowerBackground2,
        s.paletteCornflowerForeground2,
      ),
      navy => (s.paletteNavyBackground2, s.paletteNavyForeground2),
      lavender => (s.paletteLavenderBackground2, s.paletteLavenderForeground2),
      purple => (s.palettePurpleBackground2, s.palettePurpleForeground2),
      grape => (s.paletteGrapeBackground2, s.paletteGrapeForeground2),
      lilac => (s.paletteLilacBackground2, s.paletteLilacForeground2),
      pink => (s.palettePinkBackground2, s.palettePinkForeground2),
      magenta => (s.paletteMagentaBackground2, s.paletteMagentaForeground2),
      plum => (s.palettePlumBackground2, s.palettePlumForeground2),
      beige => (s.paletteBeigeBackground2, s.paletteBeigeForeground2),
      mink => (s.paletteMinkBackground2, s.paletteMinkForeground2),
      platinum => (s.palettePlatinumBackground2, s.palettePlatinumForeground2),
      anchor => (s.paletteAnchorBackground2, s.paletteAnchorForeground2),
    };
  }
}

/// An icon on a coloured square, for the start of a row or a card.
///
/// ```dart
/// Fluent2IconTile(Fluent2Icon(Fluent2Icons.folder), hue: Fluent2Hue.cornflower, semanticLabel: 'Folder')
/// ```
class Fluent2IconTile extends StatelessWidget {
  /// A tile with [icon].
  const Fluent2IconTile(
    this.icon, {
    this.hue = Fluent2Hue.brand,
    this.size = 40,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// The colour.
  final Fluent2Hue hue;

  /// The width and height, from 24 to 48.
  final double size;

  /// The name for a screen reader; when null, it isn't read.
  final String? semanticLabel;

  /// The size of the icon in a tile of [size].
  static double glyphOf(double size) => size >= 48
      ? 28
      : size >= 40
      ? 24
      : size >= 32
      ? 20
      : 16;

  /// Its style, over [Fluent2ComponentThemes.iconTile], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.iconTile],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final (fill, ink) = hue.of(t);
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(
          Fluent2Avatar.squareRadius(size, context.fluent2Theme),
        ),
      ),
      // Fluent's stroke that only high contrast shows.
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: t.colors.transparentStroke),
        borderRadius: BorderRadius.circular(
          Fluent2Avatar.squareRadius(size, context.fluent2Theme),
        ),
      ),
      child: fluent2IconSlot(icon, size: glyphOf(size), color: ink),
    );
    final name = semanticLabel;
    if (name == null) return ExcludeSemantics(child: tile);
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: tile,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(
        EnumProperty<Fluent2Hue>('hue', hue, defaultValue: Fluent2Hue.brand),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A date as a small block, for the start of a row or a card about an event.
///
/// ```dart
/// Fluent2DateBlock(date: DateTime(2026, 11, 3), emphasis: true)
/// ```
class Fluent2DateBlock extends StatelessWidget {
  /// A block with [date].
  const Fluent2DateBlock({
    required this.date,
    this.emphasis = false,
    this.compact = false,
    this.style,
    super.key,
  });

  /// The date.
  final DateTime date;

  /// Whether it is in the brand colour, as for today.
  final bool emphasis;

  /// Whether it leaves out the weekday.
  final bool compact;

  /// Its style, over [Fluent2ComponentThemes.calendar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final fill = emphasis ? fluent2BrandWell(t) : fluent2Well(t);
    final ink = emphasis ? t.colors.brandForeground2 : t.textSecondary;
    final figure = emphasis ? t.colors.brandForeground2 : t.textPrimary;
    // The reader's names and digits: Arabic ones in Arabic.
    final names = RawWidgetsLocalizations.of(context);
    return Semantics(
      label: names.formatFullDate(date),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: EdgeInsets.symmetric(
          horizontal: t.spacing.s,
          vertical: t.spacing.xs,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: t.colors.transparentStroke),
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact)
              Text(
                names.formatShortWeekday(date.weekday),
                maxLines: 1,
                style: t.caption1.c(ink),
              ),
            Text(
              names.formatDecimal(date.day),
              maxLines: 1,
              style: t.title3.figuresIn(t).c(figure),
            ),
            Text(
              names.formatShortMonth(date),
              maxLines: 1,
              style: t.caption1.c(ink),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('date', date))
      ..add(FlagProperty('emphasis', value: emphasis, ifTrue: 'emphasis'))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}
