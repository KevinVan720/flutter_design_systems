import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';

/// An option of a [SpectrumSegmentedControl].
///
/// {@category Inputs}
@immutable
class SpectrumSegment<T> {
  /// An option with [label] that stands for [value].
  const SpectrumSegment({
    required this.value,
    required this.label,
    this.icon,
    this.showLabel = true,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label. When only the [icon] is shown, it is the name for a screen
  /// reader.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the label is shown beside the [icon].
  final bool showLabel;

  /// Whether it can be selected.
  final bool enabled;
}

/// A few options side by side, of which one is selected, such as list or grid.
///
/// For several at the same time, use a [SpectrumToggleButtonGroup].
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
  /// A control with [segments].
  const SpectrumSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<SpectrumSegment<T>> segments;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether the options share the whole width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.segmentedStyle]. In the state
  /// `selected`, `backgroundColor`, the border, `borderRadius` and `shadows`
  /// are those of the marker behind the selected option.
  ///
  /// Doesn't use `padding` and `minimumSize`.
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
    final words = segment.showLabel || icon == null;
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
