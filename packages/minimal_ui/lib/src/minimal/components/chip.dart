import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// A chip that switches a filter or picks one of a few choices, with an
/// optional [count]. Put several in a [MinimalChipRow].
///
/// ```dart
/// MinimalChip(const Text('Open'), count: 2, selected: filter == 1, onPressed: () => setFilter(1))
/// ```
class MinimalChip extends StatelessWidget {
  /// A chip labelled [label].
  const MinimalChip(
    this.label, {
    super.key,
    this.selected = false,
    this.onPressed,
    this.icon,
    this.leading,
    this.count,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called when pressed; null disables the chip.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Something before the label in place of [icon], such as
  /// `MinimalStatusIcon(status, size: 14)`.
  final Widget? leading;

  /// A number after the label: how many results the filter has.
  final int? count;

  /// Its style, over [MinimalComponentThemes.chip].
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final glyph = icon;
    final leading = this.leading;
    final count = this.count;
    final layers = <MinimalStyle?>[style, t.components.chip];
    // A disabled chip's choice is said by its hairline alone, in the muted
    // ink: the full ink would read stronger than the enabled chips beside
    // it once dimmed, most of all on a dark ground.
    final enabled = onPressed != null;
    final chosenInk = enabled ? t.foreground : t.mutedForeground;
    // A chip is a capsule by role, in the scale's own family.
    final own = RawStyleOf(layers, const {}).outline(t, RawCorner.full);
    final pad = t.density.padding(
      EdgeInsets.only(
        left: glyph != null || leading != null
            ? MinimalControlMetrics.pillPadGlyph
            : MinimalControlMetrics.pillPad,
        right: MinimalControlMetrics.pillPad,
      ),
    );
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      // A chip with no action is disabled.
      enabled: enabled,
      shape: own,
      style: RawStyleOf(layers, const {}).press,
      selected: selected,
      builder: (context, states) {
        final so = RawStyleOf(layers, states);
        final inkTo =
            so.foregroundColor ??
            (selected && enabled ? t.foreground : t.mutedForeground);
        final least = so.minimumSize;
        // The face and its ink lerp to each state (Minimal's short fade).
        return MinimalAnimatedBox(
          duration: MinimalMotion.of(context).fast,
          foregroundColor: inkTo,
          constraints: so.boxConstraints(
            BoxConstraints(
              minWidth: least?.width ?? 0,
              minHeight:
                  least?.height ??
                  minimalGrownHeight(
                    context,
                    t.density.height(MinimalChromeMetrics.controlSm),
                  ),
            ),
          ),
          padding:
              so.paddingIn(context) ??
              EdgeInsetsDirectional.only(start: pad.left, end: pad.right),
          decoration: minimalFrame(
            so.outline(t, RawCorner.full),
            fill: so.backgroundColor ?? t.card,
            side: so.borderSide(selected ? chosenInk : t.border, t.borderWidth),
            shadows: so.lift(t, null),
          ),
          builder: (context, lerped) {
            final ink = lerped ?? inkTo;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ] else if (glyph != null) ...[
                  minimalGlyph(
                    glyph,
                    size: so.iconSize ?? MinimalIconSize.i14,
                    color: ink,
                  ),
                  const SizedBox.square(
                    dimension: MinimalChromeMetrics.iconGap,
                  ),
                ],
                Flexible(
                  child: minimalCapLabel(
                    minimalText(
                      label,
                      style: so.text(
                        t.control.copyWith(
                          fontSize: MinimalControlMetrics.pillLabel,
                        ),
                        ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox.square(
                    dimension: MinimalControlMetrics.countGap,
                  ),
                  minimalCapLabel(
                    Text(
                      RawWidgetsLocalizations.of(context).formatDecimal(count),
                      style: t.countFigure.c(t.mutedForeground),
                      maxLines: 1,
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A row of chips that continues on the next line when it is full.
///
/// ```dart
/// MinimalChipRow(children: [for (final f in filters) MinimalChip(Text(f.name), count: f.count, selected: f == on, onPressed: () => pick(f))])
/// ```
class MinimalChipRow extends StatelessWidget {
  /// The chips in [children].
  const MinimalChipRow({
    super.key,
    required this.children,
    this.spacing = MinimalChromeMetrics.iconGap,
    this.runSpacing = MinimalChromeMetrics.iconGap,
  });

  /// The chips.
  final List<Widget> children;

  /// The space between two chips. It grows where their tap targets need more.
  final double spacing;

  /// The space between two lines of chips. It grows where their tap targets
  /// need more.
  final double runSpacing;

  @override
  Widget build(BuildContext context) => RawChipGroup(
    spacing: spacing,
    runSpacing: runSpacing,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DoubleProperty(
          'spacing',
          spacing,
          defaultValue: MinimalChromeMetrics.iconGap,
        ),
      )
      ..add(
        DoubleProperty(
          'runSpacing',
          runSpacing,
          defaultValue: MinimalChromeMetrics.iconGap,
        ),
      );
  }
}
