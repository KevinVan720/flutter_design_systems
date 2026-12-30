import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';
import 'ground.dart';

/// A segment of a [NothingSegmentedButton] or an option of a
/// [NothingToggleGroup].
///
/// {@category Inputs}
@immutable
class NothingSegment<T> {
  /// A segment for [value], called [label].
  const NothingSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its label.
  final String label;

  /// The icon before the label.
  final Widget? icon;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few options beside each other, of which one is chosen.
///
/// ```dart
/// NothingSegmentedButton<int>(
///   segments: const [
///     NothingSegment(value: 1, label: 'Monday'),
///     NothingSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Inputs}
class NothingSegmentedButton<T> extends StatelessWidget {
  /// A control with [segments], of which that of [value] is chosen.
  const NothingSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The segments in their order.
  final List<NothingSegment<T>> segments;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.segmentedStyle]: the text, the space
  /// inside, the height ([NothingStyle.minimumSize]) and the mouse cursor.
  /// [NothingStyle.backgroundColor] in [WidgetState.selected] is behind the
  /// chosen segment.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).segmentedStyle];
    final change = onChanged;
    final byValue = {for (final s in segments) s.value: s};
    final chosen = segments.indexWhere((s) => s.value == value);
    return RawSegmentedButton<T>(
      options: [for (final s in segments) s.value],
      selected: {if (chosen >= 0) segments[chosen].value},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.semanticLabel ?? byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: NothingPart.cursor(layers, enabled: change != null),
      layoutBuilder: (context, items) =>
          _well(context, layers, items, chosen, off: change == null),
      itemBuilder: (context, v, states) =>
          _segment(context, layers, byValue[v]!, states),
    );
  }

  Widget _well(
    BuildContext context,
    List<NothingStyle?> layers,
    List<Widget> items,
    int chosen, {
    required bool off,
  }) {
    final part = NothingPart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final c = part.colors;
    final words = part.text(part.type.label, c.ink);
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) *
            (words.height ?? 1.2) +
        part.padding(EdgeInsets.zero).vertical;
    // Half of one segment: segments under one another don't make one tall pill.
    final round =
        math.max(
          RawTapTargets.of(context).sizeOn().height,
          math.max(part.bankHeight, line + 4),
        ) /
        2;
    return NothingSurface(
      face: part.rimmed(
        NothingFace(
          // On a card the pill is the darker grey, on the page the card's white.
          fill: NothingGround.isCard(context) ? c.disc : c.card,
          radius: math.min(part.corners.control, round),
          opacity: off ? 0.38 : 1,
        ),
      ),
      child: Padding(
        // Above and below, the pill's edge belongs to the segments' taps.
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: NothingGlideRow(
          index: chosen,
          equal: true,
          expand: expand,
          stacks: true,
          piece: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: NothingSurface(
              face: NothingFace(
                fill: part.look.backgroundColor ?? c.main,
                radius: part.corners.control,
                opacity: off ? 0.38 : 1,
              ),
            ),
          ),
          children: items,
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    List<NothingStyle?> layers,
    NothingSegment<T> segment,
    Set<WidgetState> states,
  ) {
    final part = NothingPart(context, layers, states);
    final c = part.colors;
    final on = states.contains(WidgetState.selected);
    final ink = part.ink(
      on
          ? c.onMain
          : part.isOver
          ? c.ink
          : c.inkMuted,
      solid: on,
    );
    final words = Text(segment.label, textAlign: TextAlign.center);
    final glyph = segment.icon;
    // The segment itself shows no face: the piece under it does. The ring of
    // focus lies in the segment, in the colour of its words where they stand on
    // the piece.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: NothingInnerRing(
        shows: part.isFocused,
        color: on ? ink : c.ink,
        radius: part.corners.control,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.bankHeight - 4),
          child: Padding(
            padding: part.padding(const EdgeInsets.symmetric(horizontal: 14)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: NothingWords(
                style: part.text(part.type.label, ink),
                textAlign: TextAlign.center,
                child: glyph == null
                    ? words
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          glyph,
                          const SizedBox(width: 7),
                          Flexible(child: words),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('segments', segments.length))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
