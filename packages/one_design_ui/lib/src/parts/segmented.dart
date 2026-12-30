import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pill_row.dart';

/// A segment of a [OneSegmentedButton] or an option of a [OneToggleGroup].
///
/// {@category Inputs}
@immutable
class OneSegment<T> {
  /// A segment for [value], called [label].
  const OneSegment({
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
/// OneSegmentedButton<int>(
///   segments: const [
///     OneSegment(value: 1, label: 'Monday'),
///     OneSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Inputs}
class OneSegmentedButton<T> extends StatelessWidget {
  /// A control with [segments], of which that of [value] is chosen.
  const OneSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The segments in their order.
  final List<OneSegment<T>> segments;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.segmentedStyle]: the text, the space inside
  /// and the mouse cursor. [OneStyle.backgroundColor] in [WidgetState.selected]
  /// is behind the chosen segment.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).segmentedStyle];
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
      mouseCursor: OnePart.cursor(layers, enabled: change != null),
      layoutBuilder: (context, items) =>
          _well(context, layers, items, chosen, off: change == null),
      itemBuilder: (context, v, states) =>
          _segment(context, layers, byValue[v]!, states),
    );
  }

  Widget _well(
    BuildContext context,
    List<OneStyle?> layers,
    List<Widget> items,
    int chosen, {
    required bool off,
  }) {
    final part = OnePart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final c = part.colors;
    final radius = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    final corner = radius ?? (part.feel.corners == 0 ? 0.0 : 100.0);
    return OneSurface(
      feel: part.feel,
      face: part.rimmed(
        OneFace(
          fill: part.ground == OneGroundKind.card
              ? c.segments
              : part.ground.cardColor(c),
          radius: corner,
          edge: c.rule,
          edgeWidth: part.isStrong ? 1 : 0,
        ),
      ),
      child: OnePillRow(
        index: chosen,
        equal: true,
        expand: expand,
        stacks: true,
        onCarried: off
            ? null
            : (index) {
                final to = segments[index];
                to.enabled ? onChanged?.call(to.value) : null;
              },
        pill: (context, held) => OneSurface(
          feel: part.feel,
          face: OneFace(
            fill:
                part.look.backgroundColor ??
                (off ? c.fade(c.segment) : c.segment),
            radius: corner,
          ),
        ),
        children: items,
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    List<OneStyle?> layers,
    OneSegment<T> segment,
    Set<WidgetState> states,
  ) {
    final part = OnePart(context, layers, states);
    final c = part.colors;
    final ink = part.isSelected
        ? part.look.foregroundColor ?? c.onSegment
        : part.ink(c.inkMuted);
    final type = part.theme.textTheme.label.copyWith(
      fontSize: 15.3,
      height: 20 / 15.3,
    );
    // As wide as it is when chosen: nothing moves as the bolder word does.
    final words = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: TextPainter.computeWidth(
          text: TextSpan(
            text: segment.label,
            style: part.text(oneWeight(type, 700), ink),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
        ).ceilToDouble(),
      ),
      child: Text(segment.label, textAlign: TextAlign.center),
    );
    final glyph = segment.icon;
    // The segment itself shows no face: the pill under it does. The line of
    // keyboard focus lies in the segment.
    return OneSurface(
      states: states,
      feel: part.feel,
      washes: !part.isSelected,
      face: OneFace(
        fill: c.card.withValues(alpha: 0),
        radius: part.feel.corners == 0 ? 0 : 100,
        line: part.isFocused ? 1 : 0,
        lineGap: oneInside,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.height(39)),
        child: Padding(
          padding: part.padding(const EdgeInsets.symmetric(horizontal: 18)),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: OneWords(
              style: part.text(
                oneWeight(type, part.isSelected ? 700 : 400),
                ink,
              ),
              textAlign: TextAlign.center,
              iconSize: 18,
              child: glyph == null
                  ? words
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        glyph,
                        const SizedBox(width: 6),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
