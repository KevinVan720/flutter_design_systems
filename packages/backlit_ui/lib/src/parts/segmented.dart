import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_row.dart';

/// One choice of a [BacklitSegmentedButton].
///
/// {@category Inputs}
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

/// A few choices side by side in one opening, of which one holds: it lies on a
/// panel with a lamp behind it.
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
/// {@category Inputs}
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
      layoutBuilder: (context, items) => backlitPanelRow(
        BacklitPart(context, layers, const {}),
        expanded: expanded,
        off: change == null,
        children: items,
      ),
      itemBuilder: (context, v, states) {
        final segment = byValue[v]!;
        final on = states.contains(WidgetState.selected);
        // There is nothing to press on the chosen one: a pointer leaves it as
        // it is.
        final part = BacklitPart(context, layers, {
          for (final state in states)
            if (!on || state != WidgetState.hovered) state,
        });
        return backlitRowPanel(
          part,
          backlitToggleFace(part, on: on, radius: part.height / 2 - 4),
          label: segment.label,
          icon: segment.icon,
          ink: part.ink(
            on || part.isOver ? part.colors.ink : part.colors.inkMuted,
          ),
        );
      },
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
