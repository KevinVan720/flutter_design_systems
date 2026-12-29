import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';

/// One choice of a [SpectrumSegmentedControl]: words, an icon, or both.
///
/// {@category Inputs}
@immutable
class SpectrumSegment<T> {
  /// The choice [value], called [label].
  const SpectrumSegment({
    required this.value,
    required this.label,
    this.icon,
    this.showsLabel = true,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words; what a screen reader says where only the [icon] shows.
  final String label;

  /// An icon before them.
  final Widget? icon;

  /// Whether the words show beside the [icon].
  final bool showsLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A few ways to see the same thing beside each other on a grey track; a white
/// piece with a black edge lies under the one in use and slides to the next.
///
/// ```dart
/// SpectrumSegmentedControl<Span>(
///   segments: const [
///     SpectrumSegment(value: Span.day, label: 'Day'),
///     SpectrumSegment(value: Span.week, label: 'Week'),
///   ],
///   value: span,
///   onChanged: (next) => setState(() => span = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumSegmentedControl<T> extends StatelessWidget {
  /// The [segments], at [value].
  const SpectrumSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices, in order.
  final List<SpectrumSegment<T>> segments;

  /// The one in use.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether they share the whole width.
  final bool expand;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.segmentedStyle]: the track, the words and
  /// the icons; in [WidgetState.selected] the piece and its edge.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).segmentedStyle];
    final change = onChanged;
    final index = segments.indexWhere((segment) => segment.value == value);
    final off = change == null || index >= 0 && !segments[index].enabled;
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final chosen = SpectrumPart(context, layers, {
      WidgetState.selected,
      if (off) WidgetState.disabled,
    });
    final byValue = {for (final segment in segments) segment.value: segment};
    return RawSegmentedButton<T>(
      options: [for (final segment in segments) segment.value],
      selected: {if (index >= 0) segments[index].value},
      onSelectionChanged: change == null
          ? null
          : (next) {
              if (next.isNotEmpty) change(next.first);
            },
      isEnabled: (v) => byValue[v]!.enabled,
      labelOf: (v) => byValue[v]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      itemBuilder: (context, v, states) =>
          _Segment<T>(segment: byValue[v]!, states: states, layers: layers),
      layoutBuilder: (context, items) => SpectrumSurface(
        face: part.rimmed(
          SpectrumFace(
            fill: part.look.backgroundColor ?? c.gray[100],
            radius: part.radius,
            corners: part.look.borderRadius?.resolve(part.direction),
          ),
        ),
        child: SpectrumGlideRow(
          index: index,
          expand: expand,
          stacks: true,
          gap: 4,
          piece: SpectrumSurface(
            face: chosen.rimmed(
              SpectrumFace(
                fill: chosen.look.backgroundColor ?? c.gray[25],
                line: chosen.look.sideColor ?? (off ? c.disabled : c.gray[900]),
                lineWidth: 2,
                radius: part.corners.card,
                corners: chosen.look.borderRadius?.resolve(part.direction),
              ),
            ),
          ),
          children: items,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('segments', segments.length))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.states,
    required this.layers,
  });

  final SpectrumSegment<T> segment;
  final Set<WidgetState> states;
  final List<SpectrumStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [spectrumInnerStyle(layers)], states);
    final chosen = part.isSelected;
    final c = part.colors;
    final ink = part.ink(
      chosen || part.isDisabled
          ? part.inkOwn
          : part.isActive
          ? c.body
          : c.subdued,
    );
    final icon = segment.icon;
    final words = segment.showsLabel || icon == null;
    final bare = icon != null && !words;
    return part.surface(
      SpectrumFace(
        fill: c.base.withValues(alpha: 0),
        radius: chosen ? part.corners.card : part.radius,
      ),
      sinks: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.heightOf(context),
          minWidth: part.height,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: bare ? 0 : part.edge),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: SpectrumSink(
              pressed: part.isPressed && !part.isDisabled,
              child: SpectrumWords(
                style: part.text(part.words, ink),
                icon: part.iconInk(ink),
                iconSize: part.look.iconSize ?? part.px(20),
                textAlign: TextAlign.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: part.gap,
                  children: [
                    ?icon,
                    if (words)
                      Flexible(
                        child: ExcludeSemantics(child: Text(segment.label)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
