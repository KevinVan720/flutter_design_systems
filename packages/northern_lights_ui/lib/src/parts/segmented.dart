import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';

/// A segment of an [AuroraSegmentedButton] or an option of an
/// [AuroraToggleGroup].
///
/// {@category Inputs}
@immutable
class AuroraSegment<T> {
  /// A segment for [value], called [label].
  const AuroraSegment({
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
/// AuroraSegmentedButton<int>(
///   segments: const [
///     AuroraSegment(value: 1, label: 'Monday'),
///     AuroraSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Inputs}
class AuroraSegmentedButton<T> extends StatelessWidget {
  /// A control with [segments], of which that of [value] is chosen.
  const AuroraSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The segments in their order.
  final List<AuroraSegment<T>> segments;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.segmentedStyle]: the light, the text, the
  /// space inside and the mouse cursor. [AuroraStyle.backgroundColor] in
  /// [WidgetState.selected] is behind the chosen segment.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).segmentedStyle];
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
      mouseCursor: AuroraPart.cursor(layers, enabled: change != null),
      layoutBuilder: (context, items) =>
          _well(context, layers, items, chosen, off: change == null),
      itemBuilder: (context, v, states) =>
          _segment(context, layers, byValue[v]!, states),
    );
  }

  Widget _well(
    BuildContext context,
    List<AuroraStyle?> layers,
    List<Widget> items,
    int chosen, {
    required bool off,
  }) {
    final part = AuroraPart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final c = part.colors;
    return AuroraSurface(
      face: part.rimmed(
        AuroraFace(
          fill: c.tray,
          hairline: 0.07,
          radius: part.height / 2,
          reach: 0,
          opacity: off ? 0.5 : 1,
        ),
      ),
      effects: part.effects,
      child: Padding(
        // Above and below, the tray's edge belongs to the segments' taps.
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: AuroraLampRow(
          index: chosen,
          equal: true,
          expand: expand,
          stacks: true,
          lamp: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: AuroraSurface(
              face: AuroraFace(
                // Without light: a brighter face in the dark look; in the light one, where the tray
                // is the greyer one, a white face with a dark line.
                fill:
                    part.look.backgroundColor ??
                    ((part.isPlain || off) && c.isDark ? c.chosen : c.raised),
                hairline: part.isPlain && !c.isDark ? 0.5 : 0.055,
                radius: part.height / 2 - 3,
                reach: 0,
                opacity: off ? 0.5 : 1,
                flare: part.isPlain || off
                    ? null
                    : const AuroraFlare(strength: 0.62, width: 0.5, height: 14),
              ),
              effects: part.effects,
            ),
          ),
          children: items,
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    List<AuroraStyle?> layers,
    AuroraSegment<T> segment,
    Set<WidgetState> states,
  ) {
    final part = AuroraPart(context, layers, states);
    final c = part.colors;
    final on = states.contains(WidgetState.selected);
    final ink = part.ink(on || part.isOver ? c.ink : c.inkMuted);
    final words = Text(segment.label, textAlign: TextAlign.center);
    final glyph = segment.icon;
    // The segment itself shows no face: the piece under it does. The line of
    // focus goes round the segment.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: AuroraSurface(
        face: AuroraFace(
          // A press shows on one that isn't chosen: what is chosen has the
          // piece under it.
          fill: c.raised.withValues(alpha: !on && part.isPressed ? 0.5 : 0),
          // The dark line of the piece under it: that of focus goes round it.
          hairline: on && part.isPlain && !c.isDark ? 0.5 : 0,
          radius: part.height / 2 - 3,
          reach: 0,
          line: part.isFocused ? 1 : 0,
        ),
        effects: part.effects,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height - 6),
          child: Padding(
            padding: part.padding(const EdgeInsets.symmetric(horizontal: 16)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AuroraWords(
                style: part.text(part.theme.textTheme.label, ink),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
