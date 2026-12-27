import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';

/// One box of a [SpectrumSelectBoxes].
///
/// {@category Inputs}
@immutable
class SpectrumSelectBox<T> {
  /// The choice of [value], which reads [label].
  const SpectrumSelectBox({
    required this.value,
    required this.label,
    this.description,
    this.illustration,
    this.enabled = true,
  });

  /// What it chooses.
  final T value;

  /// Its name.
  final String label;

  /// A line under the name; it shows where the boxes lie on their side.
  final String? description;

  /// A picture, a `SpectrumIllustration`; 48 wide.
  final Widget? illustration;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Large boxes with a picture, to choose one of a few things, or several.
///
/// ```dart
/// SpectrumSelectBoxes<Kind>(
///   semanticLabel: 'What for',
///   boxes: const [
///     SpectrumSelectBox(
///       value: Kind.travel,
///       label: 'Travel',
///       illustration: SpectrumIllustration(SpectrumIllustrations.paperairplane),
///     ),
///     SpectrumSelectBox(value: Kind.office, label: 'Office'),
///   ],
///   value: kind,
///   onChanged: (next) => setState(() => kind = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumSelectBoxes<T> extends StatelessWidget {
  /// The boxes [boxes], of which one can be chosen.
  const SpectrumSelectBoxes({
    super.key,
    required this.boxes,
    required this.value,
    required this.onChanged,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
  }) : selected = const {},
       onSelectionChanged = null,
       _several = false;

  /// The boxes [boxes], of which several can be chosen.
  const SpectrumSelectBoxes.multiple({
    super.key,
    required this.boxes,
    required this.selected,
    required this.onSelectionChanged,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
  }) : value = null,
       onChanged = null,
       _several = true;

  /// The boxes, in order.
  final List<SpectrumSelectBox<T>> boxes;

  /// The one chosen.
  final T? value;

  /// Called with the choice made; null turns them off.
  final ValueChanged<T>? onChanged;

  /// The ones chosen, where several can be.
  final Set<T> selected;

  /// Called with the ones that are to be chosen; null turns them off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The picture over the name, or before it with the description under the
  /// name.
  final Axis direction;

  /// What a screen reader calls them.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.selectBoxStyle]: the box, its edge, the
  /// words, the picture and the padding.
  final SpectrumStyle? style;

  final bool _several;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).selectBoxStyle];
    final change = onChanged, changeAll = onSelectionChanged;
    final many = _several;
    final grid = LayoutBuilder(
      builder: (context, room) {
        final scale = SpectrumTheme.of(context).textTheme.scale.factor;
        final down = direction == Axis.vertical;
        final most = (down ? 170 : 368) * scale;
        final least = (down ? 144 : 188) * scale;
        const gap = 24.0;
        final columns = room.hasBoundedWidth
            ? ((room.maxWidth + gap) / (least + gap)).floor().clamp(
                1,
                math.max(1, boxes.length),
              )
            : boxes.length;
        final width = room.hasBoundedWidth
            ? math.min(most, (room.maxWidth - gap * (columns - 1)) / columns)
            : most;
        return RawChipGroup(
          spacing: gap,
          runSpacing: gap,
          alignment: WrapAlignment.center,
          children: [
            for (final box in boxes)
              SizedBox(
                width: width,
                child: many
                    ? RawButton(
                        role: RawButtonRole.checkbox,
                        checked: selected.contains(box.value),
                        selected: selected.contains(box.value),
                        onPressed: changeAll == null || !box.enabled
                            ? null
                            : () => changeAll(
                                selected.contains(box.value)
                                    ? selected.difference({box.value})
                                    : {...selected, box.value},
                              ),
                        mouseCursor: SpectrumPart.cursor(
                          layers,
                          enabled: changeAll != null && box.enabled,
                        ),
                        builder: (context, states, _) =>
                            _box(SpectrumPart(context, layers, states), box),
                      )
                    : SpectrumGroupChoice<T>(
                        value: box.value,
                        isChosen: box.value == value,
                        enabled: change != null && box.enabled,
                        layers: layers,
                        size: SpectrumSize.m,
                        builder: (context, part) => _box(part, box),
                      ),
              ),
          ],
        );
      },
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: many
          ? grid
          : RadioGroup<T>(
              groupValue: value,
              onChanged: (next) {
                if (next != null) change?.call(next);
              },
              child: RawRadioGroupTraversal<T>(child: grid),
            ),
    );
  }

  Widget _box(SpectrumPart part, SpectrumSelectBox<T> box) {
    final c = part.colors;
    final down = direction == Axis.vertical;
    final on = part.isSelected && !part.isDisabled;
    final ink = part.ink(part.inkOwn);
    final name = DefaultTextStyle(
      style: part.text(
        down ? part.words : spectrumWeight(part.words, 700),
        ink,
      ),
      child: Text(box.label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final more = box.description;
    final sign = switch (box.illustration) {
      final own? => IconTheme.merge(
        data: IconThemeData(
          size: part.look.iconSize ?? part.px(48),
          color: part.iconInk(part.inkOwn),
        ),
        child: own,
      ),
      null => null,
    };
    final inner = down
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (sign != null) ...[sign, const SizedBox(height: 8)],
              name,
            ],
          )
        : Row(
            children: [
              if (sign != null) ...[sign, const SizedBox(width: 10)],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    name,
                    if (more != null) ...[
                      const SizedBox(height: 2),
                      Text(more, style: part.words.copyWith(color: ink)),
                    ],
                  ],
                ),
              ),
            ],
          );
    return part.surface(
      SpectrumFace(
        fill: part.isDisabled ? c.disabledFill : c.layer2,
        line: on ? c.gray[900] : null,
        lineWidth: 2,
        radius: part.corners.card,
        elevation: part.isDisabled
            ? SpectrumElevation.none
            : on || part.isHovered
            ? SpectrumElevation.elevated
            : SpectrumElevation.emphasized,
      ),
      child: Stack(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.px(down ? 170 : 80)),
            child: Padding(
              padding: part.padding(
                down
                    ? const EdgeInsets.all(26)
                    : const EdgeInsetsDirectional.fromSTEB(34, 18, 26, 18),
              ),
              child: Center(heightFactor: 1, child: inner),
            ),
          ),
          if (_several && !part.isDisabled)
            PositionedDirectional(
              top: 10,
              start: 10,
              child: ExcludeSemantics(
                child: spectrumCheckFace(
                  part.still,
                  value: part.isSelected,
                  emphasized: false,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('boxes', boxes.length))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
