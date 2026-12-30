import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// The padding of a filter.
abstract final class _FilterMetrics {
  static const double pad = MinimalChromeMetrics.filterPad;
}

/// A filter for a list, such as "Open 2". Put several in a [MinimalFilterBar];
/// one of them is selected, and your app keeps which.
///
/// ```dart
/// MinimalFilter(const Text('Open'), count: 2, selected: view == 1, onPressed: () => setView(1))
/// ```
class MinimalFilter extends StatelessWidget {
  /// A filter labelled [label].
  const MinimalFilter(
    this.label, {
    super.key,
    this.count,
    this.icon,
    this.leading,
    this.selected = false,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// A number after the label, such as how many rows it leaves; null for none.
  final int? count;

  /// An icon before the label.
  final Widget? icon;

  /// Something of your own before the label in place of [icon], such as a
  /// `MinimalStatusIcon`.
  final Widget? leading;

  /// Whether it is selected.
  final bool selected;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The height of a filter.
  static const double height = MinimalChromeMetrics.controlSm;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.filter].
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final count = this.count;
    final icon = this.icon;
    final leading = this.leading;
    final ink = selected ? t.foreground : t.mutedForeground;
    final base = RawStyleOf(
      [style, t.components.filter],
      {
        if (selected) WidgetState.selected,
        if (onPressed == null) WidgetState.disabled,
      },
    );
    final outline = base.outlineOr(
      t,
      RawCorner.small,
      MinimalShapes.inset(t.shapes.small, 1),
    );
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      enabled: onPressed != null,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      shape: outline,
      style: base.press,
      semanticLabel: switch (minimalSlotText(label)) {
        final words? when count != null =>
          '$words, ${RawWidgetsLocalizations.of(context).formatDecimal(count)}',
        final words => words,
      },
      builder: (context, states) {
        final so = RawStyleOf(
          [style, t.components.filter],
          {...states, if (selected) WidgetState.selected},
        );
        return ExcludeSemantics(
          child: AnimatedContainer(
            duration: MinimalMotion.of(context).fast,
            curve: MinimalMotion.of(context).curve,
            // A small control's height at the theme's density, level with a
            // small button or icon button beside the strip.
            constraints: so.boxConstraints(
              BoxConstraints(
                minHeight: minimalGrownHeight(
                  context,
                  t.density.height(height),
                ),
              ),
            ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(horizontal: _FilterMetrics.pad),
            decoration: minimalFrame(
              outline,
              fill:
                  so.backgroundColor ??
                  t.foreground.withValues(
                    alpha: states.contains(WidgetState.hovered) ? 0.07 : 0,
                  ),
              // Every filter keeps the hairline's width so selecting one
              // never shifts its neighbours; only the selected one shows it,
              // in the ink, as a chosen chip's does (no tinted pill).
              side:
                  so.side ??
                  minimalLineSide(
                    so.sideColor ??
                        (selected
                            ? t.foreground
                            : t.foreground.withValues(alpha: 0)),
                    t.hairline,
                  ),
              shadows: so.lift(t, null),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ] else if (icon != null) ...[
                  minimalGlyph(
                    icon,
                    size: so.iconSize ?? MinimalIconSize.i14,
                    color: so.iconColor ?? ink,
                  ),
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ],
                minimalCapLabel(
                  minimalText(
                    label,
                    style: so.text(
                      selected ? t.bodySmall.medium : t.bodySmall,
                      so.foregroundColor ?? ink,
                    ),
                    maxLines: 1,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                  minimalCapLabel(
                    Text(
                      RawWidgetsLocalizations.of(context).formatDecimal(count),
                      // A count is data: the secondary ink, which clears AA,
                      // never the tertiary.
                      style: t.countFigure.c(t.mutedForeground),
                      maxLines: 1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row of [MinimalFilter]s above a list. It scrolls sideways when they don't
/// fit.
///
/// ```dart
/// MinimalFilterBar(children: [for (final (i, f) in filters.indexed) MinimalFilter(Text(f.label), count: f.count, selected: i == view, onPressed: () => setView(i))])
/// ```
class MinimalFilterBar extends StatelessWidget {
  /// A row of [children].
  const MinimalFilterBar({
    super.key,
    required this.children,
    this.trailing,
    this.divider = true,
    this.padding,
    this.style,
  });

  /// The filters, usually [MinimalFilter]s.
  final List<Widget> children;

  /// Something at the end that doesn't scroll, such as a button to sort.
  final Widget? trailing;

  /// Whether it has a line below.
  final bool divider;

  /// The padding; null uses the style's, or [defaultPadding].
  final EdgeInsetsDirectional? padding;

  /// Its style, over [MinimalComponentThemes.filterBar]. `side` is the line of
  /// [divider].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// The padding when none is given.
  static const EdgeInsetsDirectional defaultPadding =
      EdgeInsetsDirectional.symmetric(
        horizontal: MinimalChromeMetrics.gutter,
        vertical: MinimalSpacing.s8,
      );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final trailing = this.trailing;
    final so = RawStyleOf([style, t.components.filterBar], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final EdgeInsetsDirectional padding =
        this.padding ??
        switch (so.paddingIn(context)) {
          final r? => EdgeInsetsDirectional.fromSTEB(
            rtl ? r.right : r.left,
            r.top,
            rtl ? r.left : r.right,
            r.bottom,
          ),
          null => defaultPadding,
        };
    return Container(
      constraints: so.boxConstraints(),
      decoration: RawBoxDecoration(
        color: so.backgroundColor,
        border: divider ? Border(bottom: so.rule(t.rule)) : null,
        boxShadow: so.lift(t, null),
      ),
      child: Row(
        children: [
          Expanded(
            child: MinimalEdgeFade(
              // No scrollbar over the filters, as over a strip of tabs.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: padding.copyWith(
                    end: trailing == null ? padding.end : MinimalSpacing.s8,
                  ),
                  // Each 28 px filter is laid out at the tap floor, the strip
                  // as tall as their targets. One filter of them is on: a
                  // radio group to a screen reader.
                  child: Semantics(
                    container: true,
                    role: SemanticsRole.radioGroup,
                    explicitChildNodes: true,
                    child: Row(
                      children: [
                        for (final (i, child) in children.indexed) ...[
                          if (i > 0)
                            const SizedBox.square(dimension: MinimalSpacing.s4),
                          child,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: padding.end),
              child: MinimalTapAlignment(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('divider', value: divider, ifFalse: 'divider: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsDirectional>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
