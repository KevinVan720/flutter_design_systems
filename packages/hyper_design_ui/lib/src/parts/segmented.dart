import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show HyperBarScope;
import 'common.dart';
import 'pill_row.dart';
import 'row_face.dart' show hyperRowHover;

/// One choice of a [HyperSegmentedButton].
///
/// {@category Inputs}
@immutable
class HyperSegment<T> {
  /// The choice [value], shown as [label].
  const HyperSegment({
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

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few choices side by side on one white bar, of which one holds: a grey pill
/// lies under it, springs to the next, and can be carried there by a finger.
///
/// ```dart
/// HyperSegmentedButton<int>(
///   segments: const [
///     HyperSegment(value: 1, label: 'Monday'),
///     HyperSegment(value: 7, label: 'Sunday'),
///   ],
///   value: first,
///   semanticLabel: 'Week starts on',
///   onChanged: (value) => setState(() => first = value),
/// )
/// ```
///
/// {@category Inputs}
class HyperSegmentedButton<T> extends StatelessWidget {
  /// The choices [segments], at [value].
  const HyperSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices, in order.
  final List<HyperSegment<T>> segments;

  /// The one chosen; null for none yet.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it is as wide as its place.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.segmentedStyle]: the feel, the words
  /// and the cursor; [HyperStyle.backgroundColor] in [WidgetState.selected] is
  /// the pill's colour.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).segmentedStyle];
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
      mouseCursor: HyperPart.cursor(layers, enabled: change != null),
      layoutBuilder: (context, items) =>
          _well(context, layers, items, chosen, off: change == null),
      itemBuilder: (context, v, states) =>
          _segment(context, layers, byValue[v]!, states),
    );
  }

  Widget _well(
    BuildContext context,
    List<HyperStyle?> layers,
    List<Widget> items,
    int chosen, {
    required bool off,
  }) {
    final part = HyperPart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final c = part.colors;
    final onPage = part.ground == HyperGroundKind.page;
    final inBar = HyperBarScope.maybeOf(context) != null;
    final radius = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    final corner = radius ?? (part.feel.corners == 0 ? 0.0 : 100.0);
    return HyperReach(
      child: HyperSurface(
        feel: part.feel,
        face: part.rimmed(
          HyperFace(
            fill: inBar
                ? c.bar
                : onPage
                ? c.card
                : c.cardOnSheet,
            // In a bar at the top it is glass, like the buttons beside it.
            material: inBar ? HyperMaterial.glass : HyperMaterial.card,
            lift: inBar ? HyperLift.low : HyperLift.none,
            radius: corner,
            // White on white needs a line round it.
            edge: inBar && !part.isStrong ? null : c.rule,
            edgeWidth: part.isStrong
                ? 1
                : c.isScene
                ? 0
                : 0.5,
          ),
        ),
        child: Padding(
          // Above and below, the bar's edge belongs to the segments' taps.
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: HyperPillRow(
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
            pill: (context, held) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: HyperSurface(
                feel: part.feel,
                face: HyperFace(
                  fill:
                      part.look.backgroundColor ??
                      (held
                          ? c.held
                          : off
                          ? c.chosen.withValues(alpha: 0.5)
                          : inBar
                          ? hyperChosenInBar(c)
                          : c.chosen),
                  radius: corner,
                ),
              ),
            ),
            children: items,
          ),
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    List<HyperStyle?> layers,
    HyperSegment<T> segment,
    Set<WidgetState> states,
  ) {
    final part = HyperPart(context, layers, states);
    final c = part.colors;
    final inBar = HyperBarScope.maybeOf(context) != null;
    final ink = part.ink(c.ink);
    final words = Text(segment.label, textAlign: TextAlign.center);
    final glyph = segment.icon;
    // The segment itself shows no face: the pill under it does. The line of
    // keyboard focus goes round the segment.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: HyperSurface(
        states: states,
        feel: part.feel,
        washes: !part.isSelected,
        hoverBy: hyperRowHover,
        face: HyperFace(
          fill: c.card.withValues(alpha: 0),
          radius: part.feel.corners == 0 ? 0 : 100,
          line: part.isFocused ? 1 : 0,
          lineGap: -2,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height(inBar ? 40 : 39) - 6,
            minWidth: inBar ? 102 : 0,
          ),
          child: Padding(
            padding: part.padding(const EdgeInsets.symmetric(horizontal: 14)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: HyperWords(
                style: part.text(part.theme.textTheme.control, ink),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
