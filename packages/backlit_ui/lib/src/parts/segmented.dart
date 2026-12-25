import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';

/// One choice of a [BacklitSegmentedButton].
///
/// {@category Choices}
@immutable
class BacklitSegment<T> {
  /// The choice [value], shown as [label].
  const BacklitSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words.
  final String label;

  /// An icon before them.
  final Widget? icon;

  /// What a screen reader says in place of [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few choices side by side in one opening, of which one holds: a lit panel
/// lies under it and glides to the next.
///
/// ```dart
/// BacklitSegmentedButton<int>(
///   segments: const [
///     BacklitSegment(value: 1, label: 'Monday'),
///     BacklitSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Choices}
class BacklitSegmentedButton<T> extends StatelessWidget {
  /// The choices [segments], at [value].
  const BacklitSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices, in order.
  final List<BacklitSegment<T>> segments;

  /// The one chosen; null for none yet.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it is as wide as its place.
  final bool expanded;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.segmentedStyle]: the light, the words and
  /// the cursor; [BacklitStyle.backgroundColor] in [WidgetState.selected] is
  /// the chosen panel's fill.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).segmentedStyle];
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
      mouseCursor: BacklitPart.cursor(layers, enabled: change != null),
      layoutBuilder: (context, items) =>
          _well(context, layers, items, chosen, off: change == null),
      itemBuilder: (context, v, states) =>
          _segment(context, layers, byValue[v]!, states),
    );
  }

  Widget _well(
    BuildContext context,
    List<BacklitStyle?> layers,
    List<Widget> items,
    int chosen, {
    required bool off,
  }) {
    final part = BacklitPart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final c = part.colors;
    return BacklitSurface(
      isWall: true,
      face: BacklitFace.opening(
        fill: c.open,
        radius: part.height / 2,
        touch: 0,
        opacity: off ? 0.5 : 1,
      ),
      effects: part.effects,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: BacklitLampRow(
          index: chosen,
          equal: true,
          expand: expanded,
          stacks: true,
          lamp: BacklitSurface(
            face: BacklitFace(
              fill: part.look.backgroundColor ?? c.raised,
              radius: part.height / 2 - 4,
              touch: 0,
              opacity: off ? 0.5 : 1,
              lamp: part.isPlain || off
                  ? null
                  : const BacklitLamp(power: 0.2, gap: 6),
            ),
            effects: part.effects,
          ),
          children: items,
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    List<BacklitStyle?> layers,
    BacklitSegment<T> segment,
    Set<WidgetState> states,
  ) {
    final part = BacklitPart(context, layers, states);
    final c = part.colors;
    final on = states.contains(WidgetState.selected);
    final ink = part.ink(on || part.isOver ? c.ink : c.inkMuted);
    final words = Text(segment.label, textAlign: TextAlign.center);
    final glyph = segment.icon;
    // The segment itself shows no panel: the one under it does. The line of
    // focus goes round the segment.
    return BacklitSurface(
      face: BacklitFace(
        fill: c.raised.withValues(alpha: 0),
        radius: part.height / 2 - 4,
        touch: 0,
        line: part.isFocused ? 1 : 0,
      ),
      effects: part.effects,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.height - 8),
        child: Padding(
          padding: part.padding(const EdgeInsets.symmetric(horizontal: 18)),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: BacklitWords(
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
