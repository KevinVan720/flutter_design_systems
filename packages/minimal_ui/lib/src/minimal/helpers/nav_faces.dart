/// How a page looks in the bar, the rail and the sidebar.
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

/// The width of a page in the rail: 56, or more when a word is wider at a large
/// text size.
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

/// The background of the current page, when [styles] set one for it alone.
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

/// How far the pages of a bar reach into the safe area below, so that the
/// background of the current page ends at the edge of the screen.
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

/// A page in the bar: the icon above the label.
class MinimalTabCell extends StatelessWidget {
  /// [item] in the bar.
  const MinimalTabCell({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
    this.foot = 0,
  });

  /// The page.
  final MinimalNavItem item;

  /// Whether it is the current page.
  final bool selected;

  /// The bar's styles; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  /// How far it reaches into the safe area, from [minimalTabFoot].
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

/// A page in the rail: the icon above the label.
class MinimalRailCell extends StatelessWidget {
  /// [item] in the rail.
  const MinimalRailCell({
    super.key,
    required this.item,
    required this.selected,
    required this.width,
    this.styles = const [],
  });

  /// The page.
  final MinimalNavItem item;

  /// Whether it is the current page.
  final bool selected;

  /// The width, from [minimalRailCellWidth].
  final double width;

  /// The rail's styles; the first that sets a property counts.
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

/// A page in the sidebar: the icon beside the label.
class MinimalSidebarRow extends StatelessWidget {
  /// [item] in the sidebar.
  const MinimalSidebarRow({
    super.key,
    required this.item,
    required this.selected,
    this.styles = const [],
  });

  /// The page.
  final MinimalNavItem item;

  /// Whether it is the current page.
  final bool selected;

  /// The sidebar's styles; the first that sets a property counts.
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
