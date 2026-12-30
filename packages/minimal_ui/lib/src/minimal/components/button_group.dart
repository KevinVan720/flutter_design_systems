/// A row of buttons joined in one frame.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/give_way_row.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// One button of a [MinimalButtonGroup]. With only an [icon] it needs a
/// [semanticLabel].
@immutable
class MinimalButtonGroupItem {
  /// A button with a label, an icon or both.
  const MinimalButtonGroupItem({
    this.label,
    this.icon,
    this.onPressed,
    this.semanticLabel,
    this.iconTrails = false,
  }) : assert(
         label != null || (icon != null && semanticLabel != null),
         'an action says its label, or shows a glyph and names it',
       );

  /// The label.
  final Widget? label;

  /// The icon.
  final Widget? icon;

  /// Called when pressed; null disables this button.
  final VoidCallback? onPressed;

  /// The name for a screen reader, for a button with only an icon.
  final String? semanticLabel;

  /// Whether the icon comes after the label, as in "Next".
  final bool iconTrails;
}

/// Buttons that belong together, joined in one frame, such as Previous and Next
/// or Bold, Italic and Link.
///
/// ```dart
/// MinimalButtonGroup(items: [MinimalButtonGroupItem(label: Text('Day'), onPressed: day), MinimalButtonGroupItem(label: Text('Week'), onPressed: week)])
/// ```
class MinimalButtonGroup extends StatelessWidget {
  /// The buttons in [items]; it needs at least one.
  const MinimalButtonGroup({
    super.key,
    required this.items,
    this.style,
    this.expand = false,
  });

  /// The buttons.
  final List<MinimalButtonGroupItem> items;

  /// Its style, over [MinimalComponentThemes.secondaryButton].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Whether it fills the width with buttons of equal width, up to
  /// [MinimalLayout.controlMax] on a window wider than a phone.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    // A const list's length is not a constant, so the count is checked here
    // and the constructor stays const.
    assert(items.isNotEmpty, 'a group holds at least one action');
    final t = context.minimalTheme;
    final layers = <MinimalStyle?>[style, t.components.secondaryButton];
    final so = RawStyleOf(layers, const {});
    final frame = so.outline(t, RawCorner.small);
    final held = so.heldCorners(t, RawCorner.small);
    final rim = so.borderSide(t.border, t.borderWidth);
    // A style's `minimumSize`, `fixedSize` and `maximumSize` hold the
    // group's height; the press of each cell keeps the tap floor.
    final height = so
        .boxSize(
          Size(
            0,
            minimalGrownHeight(
              context,
              t.density.height(MinimalChromeMetrics.control),
            ),
          ),
        )
        .height;
    final n = items.length;
    // The hairline between two cells, the frame's own rim: full height
    // inside the frame, so it meets the rim top and bottom.
    Widget hairline() => Container(width: rim.width, color: rim.color);
    Widget cell(int i) => _Cell(
      item: items[i],
      layers: layers,
      shape: held == null
          ? minimalCell(frame, index: i, count: n, inset: rim.width)
          : minimalHeldCell(t, held, index: i, count: n, inset: rim.width),
      height: height - 2 * rim.width,
    );

    // The frame's decoration already pads its content by the rim's width,
    // so the cells and hairlines start right inside the rim.
    final bar = Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        height: height,
        decoration: minimalFrame(
          frame,
          fill: so.backgroundColor ?? t.card,
          side: rim,
          shadows: so.lift(t, null),
        ),
        child: expand
            // Even shares in whole pixels (the leftover pixels one each to
            // the first cells), so every hairline lands on a pixel and
            // draws one sharp line rather than two pale halves.
            ? LayoutBuilder(
                builder: (context, constraints) {
                  final free = constraints.maxWidth - (n - 1) * rim.width;
                  final whole = free.isFinite ? free.floor() : 0;
                  final share = whole ~/ n;
                  final extra = whole - share * n;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        if (i > 0) hairline(),
                        Expanded(
                          flex: share < 1 ? 1 : share + (i < extra ? 1 : 0),
                          child: cell(i),
                        ),
                      ],
                    ],
                  );
                },
              )
            // Each cell keeps its width where the words fit; where they do
            // not (large text, a phone's column) the cells give way in
            // proportion and ellipsize, the hairlines between them kept.
            // A cell's width is rounded up to a whole pixel so the
            // hairlines fall on pixels.
            : MinimalGiveWayRow(
                stretch: true,
                fixed: {for (var i = 1; i < n; i++) 2 * i - 1},
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) hairline(),
                    IntrinsicWidth(stepWidth: 1, child: cell(i)),
                  ],
                ],
              ),
      ),
    );
    // At a finger the strip stands in a band as tall as the floor, each
    // cell a finger wide.
    final banded = minimalTapStrip(context, so.sizedAcross(bar));
    // Expanded, it fills a phone's column and stops at the control measure
    // (320) from a tablet up, as an expanded button.
    if (expand) return MinimalLayout.capControl(context, banded);
    // The frame hugs its cells, also in a column that stretches it.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: banded,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalButtonGroupItem>('items', items))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'));
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.item,
    required this.layers,
    required this.shape,
    required this.height,
  });

  final MinimalButtonGroupItem item;
  final List<MinimalStyle?> layers;
  final OutlinedBorder shape;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final label = item.label;
    final icon = item.icon;
    return MinimalPressable(
      onPressed: item.onPressed,
      enabled: item.onPressed != null,
      shape: shape,
      // The cell's ring stays inside the frame: outside it would cross the
      // neighbour's hairline.
      focusInside: true,
      semanticLabel: item.semanticLabel,
      builder: (context, states) {
        final so = RawStyleOf(layers, states);
        final ink = so.foregroundColor ?? t.foreground;
        final glyph = icon == null
            ? null
            : minimalGlyph(
                icon,
                size: so.iconSize ?? MinimalIconSize.i16,
                color: ink,
              );
        final trails = item.iconTrails && label != null;
        return Container(
          height: height,
          padding:
              so.paddingIn(context) ??
              t.density.padding(
                EdgeInsets.symmetric(
                  horizontal: label == null
                      ? MinimalSpacing.s8
                      : MinimalSpacing.s12,
                ),
              ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null && !trails) glyph,
              if (glyph != null && label != null && !trails)
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
              if (label != null)
                Flexible(
                  child: minimalCapLabel(
                    minimalText(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: so.text(t.control, ink),
                    ),
                  ),
                ),
              if (glyph != null && trails) ...[
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
                glyph,
              ],
            ],
          ),
        );
      },
    );
  }
}
