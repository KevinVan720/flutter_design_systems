/// A row of buttons that switch things on and off.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/give_way_row.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/slots.dart';
import '../theme.dart';

/// A button of a [MinimalToggleGroup]. With only an [icon] it needs a
/// [semanticLabel].
///
/// ```dart
/// MinimalToggleItem('bold', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold')
/// ```
@immutable
class MinimalToggleItem<T> {
  /// A button for [value], with a label, an icon or both.
  const MinimalToggleItem(
    this.value, {
    this.label,
    this.icon,
    this.semanticLabel,
    this.enabled = true,
  }) : assert(label != null || icon != null, 'a toggle shows words or a glyph');

  /// Its value.
  final T value;

  /// The label.
  final Widget? label;

  /// An icon, before the label or alone.
  final Widget? icon;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Whether it can be used.
  final bool enabled;
}

/// Joined buttons that switch things on and off, such as bold and italic. One
/// can be on at a time, or any number with [multiSelectionEnabled].
///
/// It is one Tab stop; the arrow keys move along it and Space presses.
///
/// ```dart
/// MinimalToggleGroup<String>(items: const [MinimalToggleItem('b', icon: Icon(LucideIcons.bold), semanticLabel: 'Bold'), MinimalToggleItem('i', icon: Icon(LucideIcons.italic), semanticLabel: 'Italic')], selected: formats, multiSelectionEnabled: true, onSelectionChanged: setFormats)
/// ```
class MinimalToggleGroup<T> extends StatelessWidget {
  /// A group of [items], those in [selected] on.
  const MinimalToggleGroup({
    super.key,
    required this.items,
    required this.selected,
    this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.semanticLabel,
    this.small = false,
    this.outlined = true,
    this.style,
  });

  /// The buttons.
  final List<MinimalToggleItem<T>> items;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be on.
  final bool multiSelectionEnabled;

  /// Whether the last one can be switched off.
  final bool emptySelectionAllowed;

  /// The name for a screen reader. Leave it null in a [MinimalFormField], whose
  /// label is read.
  final String? semanticLabel;

  /// Whether it is 28 high instead of 32.
  final bool small;

  /// Whether it has a frame.
  final bool outlined;

  /// Its style. The theme has none for it. `backgroundColor`, `foregroundColor`
  /// and `textStyle` are for each button, by its state; the border is the
  /// frame's.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = onSelectionChanged != null;
    final layers = <MinimalStyle?>[style];
    final strip = RawStyleOf(layers, minimalStates(enabled: enabled));
    // The strip's height: a style's `minimumSize`, held by its
    // `fixedSize` and `maximumSize`; else the control's own.
    final height = strip
        .boxSize(
          Size(
            0,
            strip.minimumSize?.height ??
                minimalGrownHeight(
                  context,
                  t.density.height(
                    small
                        ? MinimalChromeMetrics.controlSm
                        : MinimalChromeMetrics.control,
                  ),
                ),
          ),
        )
        .height;
    final outline = strip.outline(t, RawCorner.small);
    final held = strip.heldCorners(t, RawCorner.small);
    // The width of the side the frame draws (a style's own, else the rim):
    // the cells stand right inside it, their corners that much less.
    final rim = strip.borderSide(t.border, t.borderWidth).width;
    final byValue = {for (final item in items) item.value: item};
    final n = items.length;
    int indexOf(T value) => items.indexWhere((item) => item.value == value);

    Widget face(T value, Set<WidgetState> states) {
      final item = byValue[value]!;
      final i = indexOf(value);
      final so = RawStyleOf(layers, states);
      final on = states.chosen;
      final inkTo =
          so.foregroundColor ??
          (states.off
              ? t.textTertiary
              : on
              ? t.foreground
              : t.mutedForeground);
      final cell = !outlined
          ? outline
          : held == null
          ? minimalCell(outline, index: i, count: n, inset: rim)
          : minimalHeldCell(t, held, index: i, count: n, inset: rim);
      final glyph = item.icon;
      final words = item.label;
      // The cell's fill and ink lerp to each state (Minimal's short fade).
      return MinimalAnimatedBox(
        foregroundColor: inkTo,
        height: outlined ? height - 2 * rim : height,
        // At a finger every cell of the joined strip stands a finger wide;
        // the band round the strip gives it the floor's height.
        constraints: BoxConstraints(
          minWidth: math.max(
            outlined ? height - 2 * rim : height,
            minimalTapTargetHeight(context),
          ),
        ),
        alignment: Alignment.center,
        padding:
            so.paddingIn(context) ??
            EdgeInsets.symmetric(
              horizontal: words == null ? 0 : MinimalControlMetrics.segmentPad,
            ),
        // On is said in ink and weight, not a fill (no tinted cell).
        decoration: minimalFrame(cell, fill: so.backgroundColor),
        foregroundDecoration: minimalStateLayer(
          t,
          cell,
          states,
          inside: outlined,
          gapColor: minimalBackgroundColor(context),
        ),
        builder: (context, lerped) {
          final ink = lerped ?? inkTo;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null)
                minimalGlyph(
                  glyph,
                  size: so.iconSize ?? MinimalIconSize.i16,
                  color: ink,
                ),
              if (glyph != null && words != null)
                const SizedBox.square(dimension: MinimalSpacing.s4),
              if (words != null)
                Flexible(
                  child: minimalCapLabel(
                    minimalText(
                      words,
                      style: so.text(
                        on
                            ? (small ? t.caption : t.bodySmall).medium
                            : (small ? t.caption : t.bodySmall),
                        ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    final group = RawSegmentedButton<T>(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      options: [for (final item in items) item.value],
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: items.any((i) => i.semanticLabel != null)
          ? (v) =>
                byValue[v]!.semanticLabel ??
                minimalSlotText(byValue[v]!.label) ??
                ''
          : null,
      itemBuilder: (context, value, states) => face(value, states),
      // Each toggle keeps its width where the words fit; where they do not
      // (large text, a phone's column) the toggles give way in proportion
      // and ellipsize, the hairlines between them kept.
      layoutBuilder: (context, cells) => MinimalGiveWayRow(
        fixed: {for (var i = 1; i < cells.length; i++) 2 * i - 1},
        children: [
          for (final (i, cell) in cells.indexed) ...[
            if (i > 0)
              outlined
                  ? Container(
                      width: t.hairline,
                      height: height - 2 * rim,
                      color: strip.sideColor ?? t.border,
                    )
                  : const SizedBox.square(dimension: MinimalSpacing.s2),
            cell,
          ],
        ],
      ),
    );

    Widget body = group;
    final lift = strip.lift(t, null);
    if (outlined || lift != null) {
      body = Container(
        padding: outlined ? EdgeInsets.all(rim) : null,
        decoration: minimalFrame(
          outline,
          side: outlined
              ? strip.borderSide(t.border, t.borderWidth)
              : BorderSide.none,
          shadows: lift,
        ),
        child: group,
      );
    }
    body = strip.sizedAcross(body);
    if (!enabled) body = Opacity(opacity: t.disabledOpacity, child: body);
    // The frame hugs its toggles, also in a column that stretches it.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      // At a finger the strip stands in a band as tall as the floor, each
      // toggle a finger wide.
      child: minimalTapStrip(context, body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalToggleItem<T>>('items', items))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiSelectionEnabled',
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'emptySelectionAllowed',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('small', value: small, ifTrue: 'small'))
      ..add(
        FlagProperty('outlined', value: outlined, ifFalse: 'outlined: false'),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
