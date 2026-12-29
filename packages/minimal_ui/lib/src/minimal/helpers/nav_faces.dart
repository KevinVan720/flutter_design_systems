/// The cells of a place in Minimal's navigation (a bar's tab, a rail's
/// cell, a sidebar's row), shared by the standalone bar, rail and sidebar
/// and by the app shell, which paints them for the states it hands over.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import 'slots.dart';
import 'styled.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'face.dart';
import '../components/nav_item.dart';

/// The rail's cell side for [items] at the text size in force: the 56 px
/// cell, wider when a label's longest word outgrows it at a large text size
/// (up to half the window).
double minimalRailCellWidth(BuildContext context, List<MinimalNavItem> items) {
  const cell = 56.0;
  final t = context.minimalTheme;
  const fontSize = MinimalChromeMetrics.tabLabel;
  final scaler = MediaQuery.textScalerOf(context);
  var cellWidth = cell;
  if (scaler.scale(fontSize) > fontSize) {
    final caption = t.caption.copyWith(fontSize: fontSize).medium;
    for (final item in items) {
      for (final word
          in item.label?.split(RegExp(r'\s+')) ?? const <String>[]) {
        final wordWidth = TextPainter.computeWidth(
          text: TextSpan(text: word, style: caption),
          textScaler: scaler,
          textDirection: Directionality.of(context),
          maxLines: 1,
        ).ceilToDouble();
        if (wordWidth > cellWidth) cellWidth = wordWidth;
      }
    }
    cellWidth = cellWidth.clamp(
      cell,
      math.max(cell, MediaQuery.sizeOf(context).width / 2),
    );
  }
  return cellWidth;
}

/// The current place's plate, where [styles] give one: a fill of its own for
/// `selected`, in their outline (else [corner]'s). A fill that is the same in
/// every state is the bar's, the rail's or the sidebar's own.
ShapeDecoration? _plate(
  MinimalThemeData t,
  List<MinimalStyle?> styles, {
  required bool selected,
  required RawCorner corner,
}) {
  if (!selected) return null;
  final so = RawStyleOf(styles, const {WidgetState.selected});
  final fill = so.backgroundColor;
  if (fill == null || fill == RawStyleOf(styles, const {}).backgroundColor) {
    return null;
  }
  return ShapeDecoration(color: fill, shape: so.outline(t, corner));
}

/// How far the tabs of a bar in [styles] run down into the safe area under
/// them. Where the current place's plate reaches its tab's lower corners, all
/// the way: it would end above the bar's foot. Else, and in a bar with room of
/// its own under the tabs, not at all.
double minimalTabFoot(BuildContext context, List<MinimalStyle?> styles) {
  final plate = _plate(
    context.minimalTheme,
    styles,
    selected: true,
    corner: RawCorner.none,
  );
  if (plate == null) return 0;
  final room = RawStyleOf(styles, const {}).paddingIn(context);
  if (room != null && room.bottom > 0) return 0;
  const tab = Rect.fromLTWH(0, 0, 64, MinimalChromeMetrics.tabHeight);
  final outline = plate.shape.getOuterPath(
    tab,
    textDirection: Directionality.of(context),
  );
  return outline.contains(tab.bottomLeft + const Offset(.5, -.5)) &&
          outline.contains(tab.bottomRight - const Offset(.5, .5))
      ? MediaQuery.paddingOf(context).bottom
      : 0;
}

/// A bar's tab: the 20 px glyph over its 10.5 px label, the text colour when
/// [selected], the quiet text colour otherwise, fading between them.
class MinimalTabCell extends StatelessWidget {
  /// The tab cell of [item].
  const MinimalTabCell({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
    this.foot = 0,
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The bar's styles, first winning: their `foreground`, `iconColor`,
  /// `iconSize` and `textStyle` for the place's state, and a `fill` of its own
  /// for `selected`: its plate.
  final List<MinimalStyle?> styles;

  /// How far it runs down into the safe area ([minimalTabFoot]), the glyph and
  /// the label where they were.
  final double foot;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label;
    return MinimalAnimatedBox(
      decoration: _plate(t, styles, selected: selected, corner: RawCorner.none),
      height: MinimalChromeMetrics.tabHeight + foot,
      padding: EdgeInsets.only(bottom: foot),
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            minimalGlyph(
              item.icon,
              size: so.iconSize ?? MinimalChromeMetrics.tabIcon,
              color: so.iconColor ?? ink,
            ),
            if (label != null) ...[
              const SizedBox(height: MinimalChromeMetrics.tabLabelGap),
              // The control announces the label.
              ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.text(
                    t.caption.medium.copyWith(
                      fontSize: MinimalChromeMetrics.tabLabel,
                      height: MinimalChromeMetrics.tabLabelLeading,
                    ),
                    ink,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A rail's cell: the glyph over its label in a cell [width] wide and at
/// least 56 px tall, the label at medium weight when [selected].
class MinimalRailCell extends StatelessWidget {
  /// The rail cell of [item].
  const MinimalRailCell({
    super.key,
    required this.item,
    required this.selected,
    required this.width,
    this.styles = const [],
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The cell's width ([minimalRailCellWidth]).
  final double width;

  /// The rail's styles, first winning: their `foreground`, `iconColor`,
  /// `iconSize` and `textStyle` for the place's state, and a `fill` of its own
  /// for `selected`: its plate.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label;
    final caption = t.caption.copyWith(fontSize: MinimalChromeMetrics.tabLabel);
    return MinimalAnimatedBox(
      decoration: _plate(
        t,
        styles,
        selected: selected,
        corner: RawCorner.small,
      ),
      width: width,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              minimalGlyph(
                item.icon,
                size: so.iconSize ?? MinimalChromeMetrics.tabIcon,
                color: so.iconColor ?? ink,
              ),
              if (label != null) ...[
                const SizedBox.square(
                  dimension: MinimalChromeMetrics.tabLabelGap,
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: so.text(selected ? caption.medium : caption, ink),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A sidebar's row: a 16 px glyph and the label on one line, a control
/// tall, the label at medium weight when [selected].
class MinimalSidebarRow extends StatelessWidget {
  /// The sidebar cell of [item].
  const MinimalSidebarRow({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
  });

  /// The place.
  final MinimalNavItem item;

  /// Whether it is the current place.
  final bool selected;

  /// The sidebar's styles, first winning: their `foreground`,
  /// `iconColor`, `iconSize` and `textStyle` for the place's state.
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (selected) WidgetState.selected});
    final inkTo =
        so.foregroundColor ?? (selected ? t.foreground : t.mutedForeground);
    final label = item.label ?? item.semanticLabel ?? '';
    return MinimalAnimatedBox(
      decoration: _plate(
        t,
        styles,
        selected: selected,
        corner: RawCorner.small,
      ),
      height: t.density.height(MinimalChromeMetrics.control),
      padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s8),
      foregroundColor: inkTo,
      builder: (context, lerped) {
        final ink = lerped ?? inkTo;
        return Row(
          children: [
            minimalGlyph(
              item.icon,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: so.iconColor ?? ink,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Expanded(
              child: minimalCapLabel(
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.text(selected ? t.body.medium : t.body, ink),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
